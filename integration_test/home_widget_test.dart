import 'package:constellate/features/home_widget/data/android_home_widget_publisher.dart';
import 'package:constellate/features/home_widget/domain/widget_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_widget/home_widget.dart';
import 'package:integration_test/integration_test.dart';

// The real home-screen widget plumbing: the texts reach the storage the Kotlin
// PriorityWidgetProvider reads, and Android accepts to redraw that provider
// (it fails if the class is missing from the APK).
//
//   flutter test integration_test/home_widget_test.dart -d <device>

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a snapshot is saved for the widget and the provider is redrawn', (tester) async {
    const snapshot = WidgetSnapshot(
      title: 'Table de routage',
      subtitle: 'Réseaux IP',
      countLine: '7 planètes à revoir · environ 2 min',
      buttonLabel: 'Réviser · 2 min',
    );
    await const AndroidHomeWidgetPublisher().publish(snapshot);

    expect(await HomeWidget.getWidgetData<String>('title'), 'Table de routage');
    expect(await HomeWidget.getWidgetData<String>('subtitle'), 'Réseaux IP');
    expect(await HomeWidget.getWidgetData<String>('button'), 'Réviser · 2 min');
    expect(await AndroidHomeWidgetPublisher.launchedFromWidget(), isFalse);
  });
}
