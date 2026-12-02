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

  /// « Créer mon cours »: returns where to go next (that course's sky), or null
  /// if the name is empty.
  Future<String?> createFirstCourse(String name) async {
    if (name.trim().isEmpty) {
      _error = 'Donne un nom à ton cours.';
      notifyListeners();
      return null;
    }
    return _run(() async {
      final course = await _courseRepo.create(name);
      return Routes.skyCourse(course.id);
    });
  }

  /// « Explorer un cours démo »: loads « Réseaux IP » and « Réseaux cellulaires ».
  Future<String?> exploreDemo() => _run(() async {
        await _demoSeeder.seed();
        return Routes.today;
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
