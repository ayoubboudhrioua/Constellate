import '../../../core/domain/concept.dart';

/// A few concepts from « Réseaux IP » so the demo doesn't start empty.
/// Same ids as the other snippets' demo data.
List<Concept> demoConcepts() {
  final createdAt = DateTime(2026, 11, 20);
  return [
    Concept(
      id: 'f9a7e869-9163-480d-b8a7-3de05b2e72ae',
      name: 'Routage',
      definition: 'Choisir le chemin qu\'un paquet suit d\'un réseau à un autre.',
      createdAt: createdAt,
    ),
    Concept(
      id: 'b360b75a-f803-46ee-9d60-b7762f123ceb',
      name: 'OSPF',
      definition: 'Protocole de routage à état de liens, qui calcule le plus court chemin.',
      createdAt: createdAt,
    ),
    Concept(
      id: 'f9de728a-b412-4af5-9341-cb8c5bae94b5',
      name: 'RIP',
      definition: 'Protocole de routage à vecteur de distance, métrique = nombre de sauts.',
      createdAt: createdAt,
    ),
    Concept(
      id: 'c0346b62-f753-488b-ae9f-8cab757b0884',
      name: 'Masque de sous-réseau',
      definition: 'Indique quelle partie d\'une adresse IP désigne le réseau.',
      createdAt: createdAt,
    ),
  ];
}
