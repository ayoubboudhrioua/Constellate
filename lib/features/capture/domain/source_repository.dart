import '../../../core/domain/source.dart';

/// Course material (`sources`) and the passages that justify each concept (`evidence_links`).
abstract interface class SourceRepository {
  Future<Source> create({
    required SourceType type,
    String? localPath,
    String? rawText,
  });

  Future<void> addEvidence({
    required String conceptId,
    required String sourceId,
    required String excerpt,
  });

  /// The evidence of one concept with its source, newest source first.
  Stream<List<Evidence>> watchEvidence(String conceptId);

  Future<List<Evidence>> getEvidence(String conceptId);
}
