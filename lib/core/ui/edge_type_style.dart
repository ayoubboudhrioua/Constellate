import '../domain/edge_type.dart';

/// One way to read a relation from the point of view of the concept on screen:
/// "OSPF — Nécessite → Table de routage" is the relation
/// "Table de routage prerequisiteOf OSPF" seen from OSPF (incoming).
class RelationDirection {
  const RelationDirection(this.type, {required this.outgoing});

  final EdgeType type;

  /// True when the concept on screen is the "from" side.
  final bool outgoing;

  /// The 8 choices of the relation picker (symmetric types appear once).
  static const List<RelationDirection> choices = [
    RelationDirection(EdgeType.prerequisiteOf, outgoing: true),
    RelationDirection(EdgeType.prerequisiteOf, outgoing: false),
    RelationDirection(EdgeType.partOf, outgoing: true),
    RelationDirection(EdgeType.partOf, outgoing: false),
    RelationDirection(EdgeType.illustrates, outgoing: true),
    RelationDirection(EdgeType.illustrates, outgoing: false),
    RelationDirection(EdgeType.contrastsWith, outgoing: true),
    RelationDirection(EdgeType.similarTo, outgoing: true),
  ];

  /// `OSPF [phrase] X`, e.g. « Prérequis de », « Nécessite ».
  String get phrase => switch ((type, outgoing)) {
        (EdgeType.prerequisiteOf, true) => 'Prérequis de',
        (EdgeType.prerequisiteOf, false) => 'Nécessite',
        (EdgeType.partOf, true) => 'Fait partie de',
        (EdgeType.partOf, false) => 'Contient',
        (EdgeType.illustrates, true) => 'Illustre',
        (EdgeType.illustrates, false) => 'Illustré par',
        (EdgeType.contrastsWith, _) => 'S\'oppose à',
        (EdgeType.similarTo, _) => 'Ressemble à',
      };
}

/// French texts for the 5 relation types.
extension EdgeTypeStyle on EdgeType {
  /// Short mono label drawn at the middle of a relation line on the Sky.
  String get monoLabel => switch (this) {
        EdgeType.prerequisiteOf => 'PRÉREQUIS',
        EdgeType.partOf => 'PARTIE DE',
        EdgeType.illustrates => 'ILLUSTRE',
        EdgeType.contrastsWith => 'CONTRASTE',
        EdgeType.similarTo => 'SIMILAIRE',
      };

  /// Group title on the Fiche concept.
  String get title => switch (this) {
        EdgeType.prerequisiteOf => 'Prérequis',
        EdgeType.partOf => 'Composition',
        EdgeType.illustrates => 'Exemples',
        EdgeType.contrastsWith => 'Contrastes',
        EdgeType.similarTo => 'Ressemblances',
      };

  /// The one-sentence explanation shown in the relation picker.
  String get explanation => switch (this) {
        EdgeType.prerequisiteOf => 'Il faut comprendre l\'un pour comprendre l\'autre.',
        EdgeType.partOf => 'L\'un est un élément de l\'autre.',
        EdgeType.illustrates => 'L\'un est un exemple concret de l\'autre.',
        EdgeType.contrastsWith => 'On les comprend mieux en les comparant.',
        // similarTo is never a prerequisite: the explanation says so.
        EdgeType.similarTo => 'Proches, mais aucun n\'est nécessaire pour comprendre l\'autre.',
      };
}
