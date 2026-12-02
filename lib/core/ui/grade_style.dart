import 'package:flutter/painting.dart';

import '../domain/grade.dart';
import '../theme/tokens.dart';

/// French label, history letter and color of each grade.
extension GradeStyle on Grade {
  String get label => switch (this) {
        Grade.again => 'À revoir',
        Grade.hard => 'Difficile',
        Grade.good => 'Bien',
        Grade.easy => 'Facile',
      };

  /// The letter in the review-history dots (design brief: A / H / G / E).
  String get letter => switch (this) {
        Grade.again => 'A',
        Grade.hard => 'H',
        Grade.good => 'G',
        Grade.easy => 'E',
      };

  Color get color => switch (this) {
        Grade.again => StatusColors.fragile,
        Grade.hard => StatusColors.due,
        Grade.good => ClayColors.sage,
        Grade.easy => BlueprintColors.cyan,
      };
}
