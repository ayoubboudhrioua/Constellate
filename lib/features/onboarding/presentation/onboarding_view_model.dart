import 'package:flutter/foundation.dart';

import '../../../core/router/routes.dart';
import '../../../core/settings/app_settings.dart';
import '../../library/domain/course_repository.dart';
import '../domain/demo_seeder.dart';

/// ViewModel of the onboarding: start with your own course, or with the demo.
/// No account, nothing leaves the phone.
class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel({
    required AppSettings settings,
    required CourseRepository courses,
    required DemoSeeder seeder,
  })  : _appSettings = settings,
        _courseRepo = courses,
        _demoSeeder = seeder;

  final AppSettings _appSettings;
  final CourseRepository _courseRepo;
  final DemoSeeder _demoSeeder;

  bool _busy = false;
  String? _error;

  bool get busy => _busy;
  String? get error => _error;

  /// « Allumer l'étoile »: returns where to go next (the galaxy), or null
  /// if the name is empty.
  Future<String?> createFirstCourse(String name) async {
    if (name.trim().isEmpty) {
      _error = 'Donne un nom à ton cours.';
      notifyListeners();
      return null;
    }
    return _run(() async {
      await _courseRepo.create(name);
      return Routes.galaxy; // the deck: « Premier cours » → « Galaxie »
    });
  }

  /// « Explorer un cours démo »: loads « Réseaux IP » and « Réseaux cellulaires ».
  Future<String?> exploreDemo() => _run(() async {
        await _demoSeeder.seed();
        return Routes.galaxy;
      });

  Future<String?> _run(Future<String> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final destination = await action();
      await _appSettings.setOnboardingDone(true);
      return destination;
    } catch (_) {
      _error = 'Quelque chose n\'a pas marché. Réessaie.';
      return null;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
