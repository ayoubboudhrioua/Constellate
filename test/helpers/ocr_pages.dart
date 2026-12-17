/// The A1 pages (Constellate: fix OCR, Dec 2026): typical text ML Kit reads, one string per printed line.
library;

const frenchParagraph = [
  'Dans un réseau IP, chaque routeur consulte sa table de routage',
  'pour choisir le prochain saut. Le protocole OSPF calcule les plus',
  "courts chemins avec l'algorithme de Dijkstra, tandis que RIP",
  "compte simplement le nombre de sauts jusqu'à la destination",
  'et annonce ses routes toutes les trente secondes.',
];

const exerciseSheet = [
  'Exercice 2',
  "Qu'est-ce qu'une métrique ?",
  "Quelle est la distance administrative d'OSPF ?",
  'Pourquoi RIP converge-t-il lentement ?',
  'Calculez le masque de sous-réseau pour 50 hôtes.',
  'Comparez les protocoles OSPF et RIP en deux phrases.',
];

const englishParagraph = [
  'The Open Shortest Path First protocol floods link-state',
  'advertisements to every router in the area, which then',
  'builds a complete map of the network topology over TCP/IP.',
];

const boardWithShortTerms = ['OSPF', 'Métrique', 'Table de routage'];
