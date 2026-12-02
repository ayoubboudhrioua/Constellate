import '../../../core/domain/concept_status.dart';
import '../../../core/domain/edge_type.dart';
import '../domain/sky_models.dart';

// Same ids as clay_planet's sample concepts, so each concept keeps the same planet.
const _routage = 'f9a7e869-9163-480d-b8a7-3de05b2e72ae';
const _tableDeRoutage = 'a1242609-528e-4b31-b926-0aae621207ee';
const _metrique = '84ecc7cd-41af-43cd-af3a-67f81575d3eb';
const _ospf = 'b360b75a-f803-46ee-9d60-b7762f123ceb';
const _distanceAdmin = '9fe53a34-c4ef-41d8-91dc-3687ccc00771';
const _rip = 'f9de728a-b412-4af5-9341-cb8c5bae94b5';
const _passerelle = '444f27b6-5898-42a9-a7a5-acffa6e71da8';
const _masque = 'c0346b62-f753-488b-ae9f-8cab757b0884';

/// The demo course « Réseaux IP » from the design brief, in memory.
// TODO(mvp): load courses, concepts and edges from the Drift repositories.
const SkyCourse demoCourse = SkyCourse(
  name: 'Réseaux IP',
  plateNumber: 1,
  concepts: [
    SkyConcept(id: _routage, name: 'Routage', box: 1, status: ConceptStatus.due),
    SkyConcept(id: _tableDeRoutage, name: 'Table de routage', box: 2, status: ConceptStatus.fragile),
    SkyConcept(id: _metrique, name: 'Métrique', box: 3, status: ConceptStatus.none),
    SkyConcept(id: _ospf, name: 'OSPF', box: 1, status: ConceptStatus.fresh),
    SkyConcept(id: _distanceAdmin, name: 'Distance administrative', box: 4, status: ConceptStatus.stable),
    SkyConcept(id: _rip, name: 'RIP', box: 2, status: ConceptStatus.due),
    SkyConcept(id: _passerelle, name: 'Passerelle par défaut', box: 5, status: ConceptStatus.stable),
    SkyConcept(id: _masque, name: 'Masque de sous-réseau', box: 1, status: ConceptStatus.due),
  ],
  edges: [
    SkyEdge(fromId: _tableDeRoutage, toId: _ospf, type: EdgeType.prerequisiteOf),
    SkyEdge(fromId: _metrique, toId: _ospf, type: EdgeType.partOf),
    SkyEdge(fromId: _rip, toId: _ospf, type: EdgeType.contrastsWith),
    SkyEdge(fromId: _masque, toId: _routage, type: EdgeType.prerequisiteOf),
  ],
);
