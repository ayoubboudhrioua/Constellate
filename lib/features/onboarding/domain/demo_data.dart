import '../../../core/domain/edge_type.dart';
import '../../../core/domain/grade.dart';

/// One past answer of the demo history: how long ago, and which grade.
typedef DemoReview = (Duration ago, Grade grade);

class DemoConcept {
  const DemoConcept({
    required this.id,
    required this.name,
    required this.definition,
    required this.importance,
    required this.createdAgo,
    this.history = const [],
  });

  /// Fixed ids: the same concept always gets the same planet.
  final String id;
  final String name;
  final String definition;
  final double importance;
  final Duration createdAgo;

  /// Replayed through the real scheduler, oldest first.
  final List<DemoReview> history;
}

class DemoCourse {
  const DemoCourse({
    required this.name,
    required this.sourceText,
    required this.concepts,
    required this.relations,
  });

  final String name;

  /// Saved as a typed source; each definition becomes an evidence excerpt.
  final String sourceText;
  final List<DemoConcept> concepts;

  /// (from name, type, to name).
  final List<(String, EdgeType, String)> relations;
}

/// The two demo courses of the design brief (« Explorer un cours démo »).
///
/// The histories are chosen so that Today shows every status: due (Routage,
/// RIP, Masque), fragile (Table de routage, Handover, Réutilisation), stable
/// (Distance administrative, Passerelle, Cellule), new (OSPF, Station de base)
/// and up to date (Métrique).
const List<DemoCourse> demoCourses = [
  DemoCourse(
    name: 'Réseaux IP',
    sourceText: 'Notes de cours — Réseaux IP, chapitre 3 : le routage (démo)',
    concepts: [
      DemoConcept(
        id: 'f9a7e869-9163-480d-b8a7-3de05b2e72ae',
        name: 'Routage',
        definition: 'Choix du chemin qu\'un paquet suit d\'un réseau à un autre, '
            'à l\'aide d\'une table de routage.',
        importance: 0.8,
        createdAgo: Duration(days: 25),
        history: [(Duration(days: 2), Grade.good)],
      ),
      DemoConcept(
        id: 'a1242609-528e-4b31-b926-0aae621207ee',
        name: 'Table de routage',
        definition: 'Liste des réseaux connus par un routeur, avec pour chacun '
            'l\'interface ou le prochain saut à utiliser.',
        importance: 0.7,
        createdAgo: Duration(days: 25),
        history: [
          (Duration(days: 6), Grade.good),
          (Duration(days: 5), Grade.again),
          (Duration(days: 5, hours: -1), Grade.hard),
          (Duration(days: 1), Grade.hard),
        ],
      ),
      DemoConcept(
        id: '84ecc7cd-41af-43cd-af3a-67f81575d3eb',
        name: 'Métrique',
        definition: 'Valeur qui mesure le coût d\'une route (sauts, bande passante, '
            'délai) ; la plus petite l\'emporte.',
        importance: 0.5,
        createdAgo: Duration(days: 25),
        history: [(Duration(days: 3), Grade.good), (Duration(days: 2), Grade.good)],
      ),
      DemoConcept(
        id: 'b360b75a-f803-46ee-9d60-b7762f123ceb',
        name: 'OSPF',
        definition: 'Protocole de routage à état de liens : chaque routeur connaît '
            'la topologie et calcule le plus court chemin.',
        importance: 0.9,
        createdAgo: Duration(hours: 3),
      ),
      DemoConcept(
        id: '9fe53a34-c4ef-41d8-91dc-3687ccc00771',
        name: 'Distance administrative',
        definition: 'Note de confiance d\'une source de routes : quand deux '
            'protocoles proposent une route, la plus faible gagne.',
        importance: 0.4,
        createdAgo: Duration(days: 25),
        history: [(Duration(days: 5), Grade.easy), (Duration(days: 2), Grade.good)],
      ),
      DemoConcept(
        id: 'f9de728a-b412-4af5-9341-cb8c5bae94b5',
        name: 'RIP',
        definition: 'Protocole de routage à vecteur de distance ; sa métrique est '
            'le nombre de sauts, limité à 15.',
        importance: 0.5,
        createdAgo: Duration(days: 25),
        history: [(Duration(days: 4), Grade.good), (Duration(days: 3), Grade.hard)],
      ),
      DemoConcept(
        id: '444f27b6-5898-42a9-a7a5-acffa6e71da8',
        name: 'Passerelle par défaut',
        definition: 'Routeur auquel un hôte envoie les paquets destinés à un réseau '
            'qu\'il ne connaît pas.',
        importance: 0.6,
        createdAgo: Duration(days: 25),
        history: [(Duration(days: 15), Grade.easy), (Duration(days: 12), Grade.easy)],
      ),
      DemoConcept(
        id: 'c0346b62-f753-488b-ae9f-8cab757b0884',
        name: 'Masque de sous-réseau',
        definition: 'Indique quelle partie d\'une adresse IP désigne le réseau et '
            'quelle partie désigne l\'hôte.',
        importance: 0.6,
        createdAgo: Duration(days: 25),
        history: [(Duration(days: 1), Grade.good)],
      ),
    ],
    relations: [
      ('Table de routage', EdgeType.prerequisiteOf, 'OSPF'),
      ('Métrique', EdgeType.partOf, 'OSPF'),
      ('RIP', EdgeType.contrastsWith, 'OSPF'),
      ('Masque de sous-réseau', EdgeType.prerequisiteOf, 'Routage'),
    ],
  ),
  DemoCourse(
    name: 'Réseaux cellulaires',
    sourceText: 'Notes de cours — Réseaux cellulaires, chapitre 1 (démo)',
    concepts: [
      DemoConcept(
        id: '26c56f66-91fd-4d2a-b4fd-1fd496537ec4',
        name: 'Handover',
        definition: 'Transfert d\'une communication en cours d\'une cellule à une '
            'autre quand l\'abonné se déplace.',
        importance: 0.7,
        createdAgo: Duration(days: 12),
        history: [
          (Duration(days: 3), Grade.again),
          (Duration(days: 3, hours: -1), Grade.hard),
          (Duration(days: 2), Grade.good),
        ],
      ),
      DemoConcept(
        id: '5c7e0893-9c8e-43c2-9b33-41d5ee0035c4',
        name: 'Cellule',
        definition: 'Zone géographique couverte par une station de base dans un '
            'réseau mobile.',
        importance: 0.8,
        createdAgo: Duration(days: 12),
        history: [(Duration(days: 10), Grade.easy), (Duration(days: 6), Grade.good)],
      ),
      DemoConcept(
        id: '6d7a3ba6-b073-45ae-be0b-b92935d52461',
        name: 'Station de base',
        definition: 'Équipement radio qui relie les téléphones d\'une cellule au '
            'cœur du réseau.',
        importance: 0.6,
        createdAgo: Duration(hours: 5),
      ),
      DemoConcept(
        id: '246bc1d8-8907-4e70-aa26-97d88e4ff169',
        name: 'Réutilisation des fréquences',
        definition: 'Emploi des mêmes fréquences dans des cellules assez éloignées '
            'pour ne pas se brouiller.',
        importance: 0.5,
        createdAgo: Duration(days: 12),
        history: [
          (Duration(days: 4), Grade.hard),
          (Duration(days: 3), Grade.again),
          (Duration(hours: 2), Grade.good),
        ],
      ),
    ],
    relations: [
      ('Cellule', EdgeType.prerequisiteOf, 'Handover'),
      ('Station de base', EdgeType.partOf, 'Cellule'),
    ],
  ),
];
