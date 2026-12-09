import 'dart:async';
import 'dart:io';

import 'package:constellate/core/router/routes.dart';
import 'package:constellate/core/settings/app_settings.dart';
import 'package:constellate/features/capture/data/method_channel_share_inbox.dart';
import 'package:constellate/features/capture/domain/pdf_pages.dart';
import 'package:constellate/features/capture/domain/shared_files.dart';
import 'package:constellate/features/capture/domain/text_recognition.dart';
import 'package:constellate/features/capture/presentation/batch_import_screen.dart';
import 'package:constellate/features/capture/presentation/ocr_screen.dart';
import 'package:constellate/features/capture/presentation/shared_import_screen.dart';
import 'package:constellate/features/onboarding/presentation/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../helpers/pump_app.dart';
import 'ocr_screen_test.dart' show FakeRecognizer, RecordingPdfRenderer;

/// Stands in for the Android side: what was shared, what was taken and forgotten.
class FakeShareInbox implements ShareInbox {
  FakeShareInbox([this.waiting]);

  SharedBatch? waiting;
  int takes = 0;
  final forgotten = <List<String>>[];
  final _arrivals = StreamController<void>.broadcast();

  /// Another app shares while Constellate is open.
  void share(SharedBatch batch) {
    waiting = batch;
    _arrivals.add(null);
  }

  @override
  Future<bool> hasPending() async => waiting != null;

  @override
  Future<SharedBatch?> take() async {
    takes++;
    final batch = waiting;
    waiting = null;
    return batch;
  }

  @override
  Stream<void> get arrivals => _arrivals.stream;

  @override
  Future<void> forget(SharedBatch batch) async => forgotten.add(batch.paths);
}

/// `pending` answers only when the test says so (the channel is slow at a cold start).
class SlowShareInbox extends FakeShareInbox {
  final answer = Completer<bool>();

  @override
  Future<bool> hasPending() => answer.future;
}

/// Keeps the file's extension, as the real store does (a PDF stays a .pdf).
class KeepingPhotoStore implements PhotoStore {
  final kept = <String>[];

  @override
  Future<String> keep(String pickedPath) async {
    kept.add(pickedPath);
    return '/app/photos/${kept.length}${pickedPath.substring(pickedPath.lastIndexOf('.'))}';
  }

  @override
  Future<void> deleteAll() async {}
}

const sharedPhoto = '/cache/shared/b1/shared_1.jpg';
const sharedPdf = '/cache/shared/b1/shared_1.pdf';
const sharedNotes = '/cache/shared/b1/shared_2.png';

/// Starts the app with [inbox], then does what main() does: the watcher asks
/// the route through routeRequests.
Future<void> pumpWithShare(
  WidgetTester tester,
  FakeShareInbox inbox, {
  KeepingPhotoStore? photos,
  PdfPageRenderer? pdfs,
  AppSettings? settings,
}) async {
  final routeRequests = ValueNotifier<String?>(null);
  await pumpApp(tester, reduceMotion: true, settings: settings, routeRequests: routeRequests, overrides: [
    Provider<ShareInbox>.value(value: inbox),
    Provider<PhotoStore>.value(value: photos ?? KeepingPhotoStore()),
    Provider<PdfPageRenderer>.value(value: pdfs ?? RecordingPdfRenderer()),
    Provider<TextRecognitionService>.value(value: FakeRecognizer(['OSPF', 'Métrique'])),
  ]);
  await SharedFilesWatcher(inbox: inbox, open: () => routeRequests.value = Routes.captureShared).start();
  await tester.pumpAndSettle();
}

void main() {
  group('refusals and the channel answer', () {
    test('one sentence per reason, singular and plural', () {
      expect(describeRefusals(const {}), isNull);
      expect(describeRefusals(const {ShareRefusal.type: 1}),
          '1 fichier ignoré : seuls les images et les PDF peuvent être importés.');
      expect(
        describeRefusals(const {ShareRefusal.tooBig: 2, ShareRefusal.tooMany: 5, ShareRefusal.unreadable: 1}),
        '2 fichiers ignorés : plus de 50 Mo.\n'
        '5 fichiers ignorés : 20 fichiers au plus à la fois.\n'
        '1 fichier ignoré : l\'autre application n\'a pas permis de le lire.',
      );
    });

    test('the answer is read defensively: junk ignored, 20 files at most', () {
      final batch = SharedBatch.fromChannel({
        'paths': [for (var i = 1; i <= 22; i++) '/cache/shared/b/shared_$i.jpg', 42, ''],
        'refused': {'type': 2, 'virus': 3, 'tooBig': 'many'},
      });
      expect(batch.paths, hasLength(maxSharedFiles));
      expect(batch.refused, {ShareRefusal.type: 2, ShareRefusal.tooMany: 2});
      expect(SharedBatch.fromChannel('nonsense').paths, isEmpty);
    });
  });

  group('SharedFilesWatcher', () {
    test('cold start: the kept « arrived » and `pending` are one share, opened once', () async {
      final inbox = SlowShareInbox();
      var opened = 0;
      final starting = SharedFilesWatcher(inbox: inbox, open: () => opened++).start();
      inbox.share(const SharedBatch(paths: [sharedPhoto])); // delivered before `pending` answers
      inbox.answer.complete(true);
      await starting;
      expect(opened, 1);

      inbox.share(const SharedBatch(paths: [sharedNotes])); // a new share later: opened again
      await Future<void>.delayed(Duration.zero);
      expect(opened, 2);
    });

    test('nothing shared: nothing opened', () async {
      var opened = 0;
      await SharedFilesWatcher(inbox: FakeShareInbox(), open: () => opened++).start();
      expect(opened, 0);
    });
  });

  group('MethodChannelShareInbox (fake channel)', () {
    const channel = MethodChannel(MethodChannelShareInbox.channelName);
    late List<String> calls;

    setUp(() {
      calls = [];
      TestWidgetsFlutterBinding.ensureInitialized();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel,
          (call) async {
        calls.add(call.method);
        return switch (call.method) {
          'pending' => true,
          'take' => {
              'paths': [sharedPhoto],
              'refused': {'type': 1},
            },
          _ => null,
        };
      });
    });

    tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));

    test('pending, take, and an arrival from Android', () async {
      final inbox = MethodChannelShareInbox();
      expect(await inbox.hasPending(), isTrue);
      final batch = await inbox.take();
      expect(batch!.paths, [sharedPhoto]);
      expect(batch.refused, {ShareRefusal.type: 1});

      final arrived = inbox.arrivals.first;
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
        MethodChannelShareInbox.channelName,
        const StandardMethodCodec().encodeMethodCall(const MethodCall('arrived')),
        (_) {},
      );
      await arrived; // completes: the watcher would open the import
      expect(calls, ['pending', 'take']);
    });

    test('forget deletes the copies and their empty batch folder', () async {
      final root = await Directory.systemTemp.createTemp('shared_test');
      addTearDown(() => root.delete(recursive: true));
      final folder = await Directory('${root.path}/b1').create();
      final first = await File('${folder.path}/shared_1.jpg').writeAsString('x');
      final second = await File('${folder.path}/shared_2.pdf').writeAsString('%PDF-');

      await MethodChannelShareInbox().forget(SharedBatch(paths: [first.path, second.path]));
      expect(first.existsSync() || second.existsSync(), isFalse);
      expect(folder.existsSync(), isFalse);
    });
  });

  group('routing a share', () {
    testWidgets('one image: the app keeps its own copy, the OCR screen reads it', (tester) async {
      final inbox = FakeShareInbox(const SharedBatch(paths: [sharedPhoto]));
      final photos = KeepingPhotoStore();
      await pumpWithShare(tester, inbox, photos: photos);

      expect(find.byType(OcrScreen), findsOneWidget);
      expect(find.widgetWithText(InputChip, 'OSPF'), findsOneWidget);
      expect(photos.kept, [sharedPhoto]);
      expect(inbox.forgotten, [
        [sharedPhoto],
      ]); // the shared copy goes once the app has its own
      expect(find.byType(SharedImportScreen), findsNothing); // replaced by the OCR screen
    });

    testWidgets('several files: « Import intelligent » sorts them, then the copies go', (tester) async {
      final inbox = FakeShareInbox(const SharedBatch(paths: [sharedPhoto, sharedNotes]));
      await pumpWithShare(tester, inbox);

      expect(find.byType(BatchImportScreen), findsOneWidget);
      expect(find.text('Import intelligent'), findsWidgets);
      expect(inbox.forgotten, isEmpty); // still being read

      Navigator.of(tester.element(find.byType(BatchImportScreen))).pop();
      await tester.pumpAndSettle();
      expect(inbox.forgotten, [
        [sharedPhoto, sharedNotes],
      ]);
      expect(find.byType(SharedImportScreen), findsNothing);
    });

    testWidgets('a PDF: its pages are rendered first, then read', (tester) async {
      final inbox = FakeShareInbox(const SharedBatch(paths: [sharedPdf]));
      final photos = KeepingPhotoStore();
      await pumpWithShare(tester, inbox, photos: photos);

      expect(photos.kept, [sharedPdf]);
      final ocr = tester.widget<OcrScreen>(find.byType(OcrScreen));
      expect(ocr.input!.sourcePath, '/app/photos/1.pdf');
      expect(ocr.input!.imagePaths, ['/tmp/pdf_pages_1/page_1.png', '/tmp/pdf_pages_1/page_2.png']);
      expect(inbox.forgotten, [
        [sharedPdf],
      ]);
    });

    testWidgets('a refused type: a French message, nothing imported', (tester) async {
      final inbox = FakeShareInbox(const SharedBatch(paths: [], refused: {ShareRefusal.type: 2}));
      final photos = KeepingPhotoStore();
      await pumpWithShare(tester, inbox, photos: photos);

      expect(find.text('2 fichiers ignorés : seuls les images et les PDF peuvent être importés.'), findsOneWidget);
      expect(find.byType(OcrScreen), findsNothing);
      expect(photos.kept, isEmpty);

      await tester.tap(find.text('Fermer'));
      await tester.pumpAndSettle();
      expect(find.byType(SharedImportScreen), findsNothing);
    });

    testWidgets('some files refused: the others are imported and the refusals are said', (tester) async {
      final inbox = FakeShareInbox(const SharedBatch(paths: [sharedPhoto], refused: {ShareRefusal.tooBig: 1}));
      await pumpWithShare(tester, inbox);

      expect(find.byType(OcrScreen), findsOneWidget);
      expect(find.text('1 fichier ignoré : plus de 50 Mo.'), findsOneWidget); // the SnackBar
    });

    testWidgets('onboarding not done: it comes first, then the import opens', (tester) async {
      final inbox = FakeShareInbox(const SharedBatch(paths: [sharedPhoto]));
      final settings = await AppSettings.load(InMemorySettingsStore({'reduceMotion': 'true'}));
      await pumpWithShare(tester, inbox, settings: settings);

      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(inbox.takes, 0); // nothing taken yet: the files wait

      await tester.tap(find.text('Passer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Explorer un cours démo'));
      await tester.pumpAndSettle();

      expect(settings.onboardingDone, isTrue);
      expect(find.byType(OcrScreen), findsOneWidget);
      // Back from the OCR screen: the Galaxie the onboarding led to.
      Navigator.of(tester.element(find.byType(OcrScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingScreen), findsNothing);
      expect(find.bySemanticsLabel(RegExp('^Cours Réseaux IP')), findsOneWidget);
    });

    testWidgets('files shared while the app is open open the import too', (tester) async {
      final inbox = FakeShareInbox();
      await pumpWithShare(tester, inbox);
      expect(find.byType(SharedImportScreen), findsNothing);

      inbox.share(const SharedBatch(paths: [sharedPhoto]));
      await tester.pumpAndSettle();
      expect(find.byType(OcrScreen), findsOneWidget);
    });

    testWidgets('a route asked before the app was built still opens', (tester) async {
      final inbox = FakeShareInbox(const SharedBatch(paths: [sharedPhoto]));
      await pumpApp(tester,
          reduceMotion: true,
          routeRequests: ValueNotifier<String?>(Routes.captureShared),
          overrides: [
            Provider<ShareInbox>.value(value: inbox),
            Provider<PhotoStore>.value(value: KeepingPhotoStore()),
            Provider<TextRecognitionService>.value(value: FakeRecognizer(['OSPF'])),
          ]);
      expect(find.byType(OcrScreen), findsOneWidget);
    });
  });
}
