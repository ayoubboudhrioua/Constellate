import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/domain/source.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/status_message.dart';
import '../domain/pdf_pages.dart';
import '../domain/shared_files.dart';
import '../domain/text_recognition.dart';
import 'ocr_screen.dart';

/// « Partager vers Constellate »: opened when another app shares images or PDFs
/// with us (`/capture/shared`). It does what « + » → « Importer » does:
/// - one file → the app keeps its own copy, then the OCR screen (a PDF's pages
///   are rendered first);
/// - several → « Import intelligent », which sorts them;
/// - nothing usable → says why in French (wrong type, too big…).
/// The shared copies are deleted once imported, like the file picker's.
class SharedImportScreen extends StatefulWidget {
  const SharedImportScreen({super.key});

  @override
  State<SharedImportScreen> createState() => _SharedImportScreenState();
}

class _SharedImportScreenState extends State<SharedImportScreen> {
  late final ShareInbox _inbox = context.read<ShareInbox>();

  /// Why nothing could be imported; null while the files are being received.
  String? _message;

  /// Several files: their copies stay while « Import intelligent » reads them.
  SharedBatch? _inProgress;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _import());
  }

  @override
  void dispose() {
    // « Import intelligent » ends with a jump to the Galaxie, which closes this screen too.
    final batch = _inProgress;
    if (batch != null) unawaited(_inbox.forget(batch));
    super.dispose();
  }

  Future<void> _import() async {
    final photos = context.read<PhotoStore>();
    final pdfs = context.read<PdfPageRenderer>();
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);

    SharedBatch? batch;
    try {
      batch = await _inbox.take(); // waits until the Android side has copied the files
    } catch (_) {
      batch = null;
    }
    if (!mounted) {
      if (batch != null) unawaited(_inbox.forget(batch));
      return;
    }
    final refusals = batch?.refusalMessage;
    if (batch == null || batch.paths.isEmpty) {
      if (refusals == null) {
        // Nothing waits (this share was already taken): close this screen only,
        // never a screen opened above it.
        if (ModalRoute.of(context)?.isCurrent ?? false) _leave(router);
      } else {
        setState(() => _message = refusals);
      }
      return;
    }
    if (refusals != null) messenger.showSnackBar(SnackBar(content: Text(refusals)));

    if (batch.paths.length > 1) {
      _inProgress = batch;
      await router.push(Routes.captureBatch, extra: batch.paths);
      _inProgress = null;
      await _inbox.forget(batch);
      if (mounted) _leave(router);
      return;
    }

    final CaptureInput input;
    try {
      final kept = await photos.keep(batch.paths.single);
      if (isPdfPath(kept)) {
        final pages = await pdfs.renderPages(kept);
        if (pages.imagePaths.isEmpty) throw StateError('no page');
        input = CaptureInput(
          imagePaths: pages.imagePaths,
          sourcePath: kept,
          sourceType: SourceType.pdf,
          pageCount: pages.pageCount,
        );
      } else {
        input = CaptureInput.photo(kept);
      }
    } catch (_) {
      if (mounted) setState(() => _message = 'Impossible d\'ouvrir ce fichier (PDF protégé ou abîmé ?).');
      return;
    } finally {
      await _inbox.forget(batch); // the app has its own copy now; the shared one goes
    }
    if (mounted) router.pushReplacement(Routes.captureOcr, extra: input);
  }

  void _leave(GoRouter router) {
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(Routes.galaxy);
    }
  }

  @override
  Widget build(BuildContext context) {
    final message = _message;
    if (message != null) {
      return AppScaffold(
        title: 'Fichiers partagés',
        body: StatusMessage(
          icon: Icons.block,
          message: message,
          actionLabel: 'Fermer',
          onAction: () => _leave(GoRouter.of(context)),
        ),
      );
    }
    return AppScaffold(
      title: 'Fichiers partagés',
      body: Center(
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: Spacing.lg),
              Text('Réception des fichiers…', style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}
