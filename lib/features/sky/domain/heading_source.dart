/// Where the phone points, as a stream of compass headings in degrees
/// (0 = Nord, 90 = Est). Mode Ciel listens to it; tests give a fake one.
///
/// A phone without a magnetometer (or an emulator) emits nothing, or an error:
/// Mode Ciel then lets the student turn the sky with a finger.
abstract interface class HeadingSource {
  Stream<double> watchHeading();
}
