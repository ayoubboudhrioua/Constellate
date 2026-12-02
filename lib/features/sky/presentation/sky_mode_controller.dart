import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/compass.dart';
import '../domain/heading_source.dart';

enum CompassState {
  /// No reading yet.
  waiting,

  /// The phone's compass is moving the sky.
  live,

  /// No compass on this phone (or it failed): the finger turns the sky.
  unavailable,
}

/// Where Mode Ciel looks: the phone's heading plus what the finger (or
/// « Viser le plus prioritaire ») added. Both always work, so the screen is
/// usable on a phone without a magnetometer, and in tests.
class SkyModeController extends ChangeNotifier {
  SkyModeController(HeadingSource source, {Duration patience = const Duration(seconds: 2)}) {
    _subscription = source.watchHeading().listen(
      (heading) {
        _sensor = heading;
        _state = CompassState.live;
        _patience?.cancel();
        notifyListeners();
      },
      onError: (Object _) {
        if (_state == CompassState.live) return; // one bad reading: keep going
        _state = CompassState.unavailable;
        notifyListeners();
      },
    );
    // No reading after a while: say so, and let the finger do it.
    _patience = Timer(patience, () {
      if (_state != CompassState.waiting) return;
      _state = CompassState.unavailable;
      notifyListeners();
    });
  }

  StreamSubscription<double>? _subscription;
  Timer? _patience;
  CompassState _state = CompassState.waiting;
  double _sensor = 0;
  double _offset = 0;

  CompassState get state => _state;

  /// Where the screen's centre looks, in degrees (0 = Nord).
  double get heading => normalizeDegrees(_sensor + _offset);

  /// Turns the view by [degrees] (positive = to the right).
  void turnBy(double degrees) {
    _offset += degrees;
    notifyListeners();
  }

  /// Turns the view so that [bearing] is in the middle.
  void aimAt(double bearing) => turnBy(angleDelta(heading, bearing));

  @override
  void dispose() {
    _patience?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}
