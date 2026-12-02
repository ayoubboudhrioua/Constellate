import 'dart:async';

import 'package:sensors_plus/sensors_plus.dart';

import '../domain/compass.dart';
import '../domain/heading_source.dart';

/// The phone's real compass: accelerometer + magnetometer (`sensors_plus`),
/// combined by [headingFromSensors] and smoothed so the sky doesn't shake.
class SensorHeadingSource implements HeadingSource {
  const SensorHeadingSource();

  @override
  Stream<double> watchHeading() {
    late StreamController<double> controller;
    final subscriptions = <StreamSubscription<Object>>[];
    Vec3? gravity;
    double? smoothed;

    void onMagnetic(MagnetometerEvent m) {
      final g = gravity;
      if (g == null) return;
      final heading = headingFromSensors(g, Vec3(m.x, m.y, m.z));
      if (heading == null) return;
      final previous = smoothed;
      smoothed = previous == null ? heading : smoothHeading(previous, heading);
      controller.add(smoothed!);
    }

    controller = StreamController<double>(
      onListen: () {
        subscriptions
          ..add(accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval)
              .listen((a) => gravity = Vec3(a.x, a.y, a.z), onError: controller.addError))
          ..add(magnetometerEventStream(samplingPeriod: SensorInterval.uiInterval)
              .listen(onMagnetic, onError: controller.addError));
      },
      onCancel: () async {
        for (final s in subscriptions) {
          await s.cancel();
        }
      },
    );
    return controller.stream;
  }
}
