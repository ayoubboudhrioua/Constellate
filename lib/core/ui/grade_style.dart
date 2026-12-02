import 'package:flutter/painting.dart';

import '../domain/grade.dart';
import '../theme/tokens.dart';

/// French label, history letter and pill color of each grade (mockup: « Tu t'en
/// souvenais ? » Oublié · Hésitant · Bien · Facile).
extension GradeStyle on Grade {
  String get label => switch (this) {
        Grade.again => 'Oublié',
        Grade.hard => 'Hésitant',
        Grade.good => 'Bien',
        Grade.easy => 'Facile',
      };

  /// The letter in the review-history dots.
  String get letter => switch (this) {
        Grade.again => 'O',
        Grade.hard => 'H',
        Grade.good => 'B',
        Grade.easy => 'F',
      };

  Color get color => switch (this) {
        Grade.again => Brand.roseOubli,
        Grade.hard => Brand.white,
        Grade.good => const Color(0xFFFFE7A6), // pale soleil
        Grade.easy => Brand.glace,
      };
}
