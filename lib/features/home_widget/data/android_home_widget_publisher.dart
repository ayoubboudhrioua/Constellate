import 'package:home_widget/home_widget.dart';

import '../domain/widget_snapshot.dart';

/// The Android home-screen widget (`home_widget`): the texts are saved where
/// the Kotlin `PriorityWidgetProvider` reads them, then Android redraws it.
class AndroidHomeWidgetPublisher implements HomeWidgetPublisher {
  const AndroidHomeWidgetPublisher();

  /// The Kotlin class in android/app/src/main/kotlin/tn/supcom/constellate/.
  static const String provider = 'tn.supcom.constellate.PriorityWidgetProvider';

  /// The link the widget opens (constellate://review).
  static const String reviewHost = 'review';

  @override
  Future<void> publish(WidgetSnapshot snapshot) async {
    await HomeWidget.saveWidgetData<String>('title', snapshot.title);
    await HomeWidget.saveWidgetData<String>('subtitle', snapshot.subtitle);
    await HomeWidget.saveWidgetData<String>('count', snapshot.countLine);
    await HomeWidget.saveWidgetData<String>('button', snapshot.buttonLabel);
    await HomeWidget.updateWidget(qualifiedAndroidName: provider);
  }

  /// True when the app was started by tapping the widget.
  static Future<bool> launchedFromWidget() async {
    final uri = await HomeWidget.initiallyLaunchedFromHomeWidget();
    return uri?.host == reviewHost;
  }

  /// Taps on the widget while the app is already running.
  static Stream<void> get taps =>
      HomeWidget.widgetClicked.where((uri) => uri?.host == reviewHost).map((_) {});
}
