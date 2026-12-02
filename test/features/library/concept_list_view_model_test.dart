import 'package:constellate/snippets/concept_list/domain/concept.dart';
import 'package:constellate/snippets/concept_list/domain/concept_repository.dart';
import 'package:constellate/snippets/concept_list/domain/in_memory_concept_repository.dart';
import 'package:constellate/snippets/concept_list/presentation/concept_list_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime day = DateTime(2026, 12, 1);

Concept concept(String id, String name) =>
    Concept(id: id, name: name, definition: '', createdAt: day);

void main() {
  late ConceptListViewModel vm;
  var nextId = 0;

  setUp(() async {
    nextId = 0;
    vm = ConceptListViewModel(
      InMemoryConceptRepository([concept('ospf', 'OSPF'), concept('rip', 'RIP')]),
      newId: () => 'new-${nextId++}',
      now: () => day,
    );
    await vm.load();
  });

  List<String> names() => vm.concepts.map((c) => c.name).toList();

  test('load gives the concepts sorted by name', () {
    expect(vm.isLoading, isFalse);
    expect(names(), ['OSPF', 'RIP']);
  });

  group('add', () {
    test('a new name is saved, trimmed, and appears in order', () async {
      final result = await vm.add(name: '  Métrique ', definition: ' Coût ');
      expect(result, isA<Saved>());
      expect(names(), ['Métrique', 'OSPF', 'RIP']);
      final saved = (result as Saved).concept;
      expect(saved.id, 'new-0');
      expect(saved.definition, 'Coût');
      expect(saved.createdAt, day);
    });

    test('same name with other case and spaces is a duplicate', () async {
      final result = await vm.add(name: '  ospf ');
      expect(result, isA<DuplicateName>());
      expect((result as DuplicateName).existing.id, 'ospf');
      expect(vm.concepts, hasLength(2)); // nothing added
    });

    test('an empty name is refused', () async {
      expect(await vm.add(name: '   '), isA<InvalidName>());
      expect(vm.concepts, hasLength(2));
    });

    test('notifies listeners so the screen rebuilds', () async {
      var notified = 0;
      vm.addListener(() => notified++);
      await vm.add(name: 'Routage');
      expect(notified, greaterThan(0));
    });
  });

  group('edit', () {
    test('changes name and definition', () async {
      final result = await vm.edit('rip', name: 'RIPv2', definition: 'Vecteur de distance');
      expect(result, isA<Saved>());
      expect(names(), ['OSPF', 'RIPv2']);
      expect(vm.concepts.last.definition, 'Vecteur de distance');
    });

    test('a concept may keep its own name, even with another case', () async {
      expect(await vm.edit('ospf', name: 'Ospf', definition: ''), isA<Saved>());
    });

    test('renaming to another concept\'s name is a duplicate', () async {
      final result = await vm.edit('rip', name: 'OSPF', definition: '');
      expect(result, isA<DuplicateName>());
      expect(names(), ['OSPF', 'RIP']); // unchanged
    });
  });

  test('delete removes the concept', () async {
    await vm.delete('ospf');
    expect(names(), ['RIP']);
  });

  test('search ignores case and surrounding spaces', () {
    vm.search('  os ');
    expect(names(), ['OSPF']);
    vm.search('xyz');
    expect(vm.concepts, isEmpty);
    expect(vm.isEmpty, isFalse); // there are concepts, just no match
  });

  group('repository', () {
    test('refuses a duplicate even if the ViewModel check is skipped', () async {
      final repo = InMemoryConceptRepository([concept('ospf', 'OSPF')]);
      expect(
        () => repo.add(concept('other', ' ospf')),
        throwsA(isA<DuplicateConceptException>()),
      );
      expect(await repo.findByName('OSPF '), isNotNull);
    });
  });
}
