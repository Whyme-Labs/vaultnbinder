import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/filing_suggestions_table.dart';

part 'filing_suggestions_dao.g.dart';

/// DAO for filing suggestion operations.
@DriftAccessor(tables: [FilingSuggestions])
class FilingSuggestionsDao extends DatabaseAccessor<AppDatabase>
    with _$FilingSuggestionsDaoMixin {
  FilingSuggestionsDao(super.db);

  /// Get all pending suggestions.
  Future<List<FilingSuggestion>> getPendingSuggestions() {
    return (select(filingSuggestions)
          ..where((s) => s.status.equals('pending'))
          ..orderBy([
            (s) => OrderingTerm.desc(s.confidence),
            (s) => OrderingTerm.desc(s.createdAt),
          ]))
        .get();
  }

  /// Get a suggestion by ID.
  Future<FilingSuggestion?> getSuggestionById(String id) {
    return (select(filingSuggestions)..where((s) => s.id.equals(id)))
        .getSingleOrNull();
  }

  /// Get suggestions for a card.
  Future<List<FilingSuggestion>> getSuggestionsForCard(String cardId) {
    return (select(filingSuggestions)
          ..where((s) => s.cardId.equals(cardId))
          ..orderBy([(s) => OrderingTerm.desc(s.createdAt)]))
        .get();
  }

  /// Get pending suggestion for a card (if any).
  Future<FilingSuggestion?> getPendingSuggestionForCard(String cardId) {
    return (select(filingSuggestions)
          ..where((s) => s.cardId.equals(cardId))
          ..where((s) => s.status.equals('pending'))
          ..limit(1))
        .getSingleOrNull();
  }

  /// Watch pending suggestions.
  Stream<List<FilingSuggestion>> watchPendingSuggestions() {
    return (select(filingSuggestions)
          ..where((s) => s.status.equals('pending'))
          ..orderBy([
            (s) => OrderingTerm.desc(s.confidence),
            (s) => OrderingTerm.desc(s.createdAt),
          ]))
        .watch();
  }

  /// Watch pending suggestions count.
  Stream<int> watchPendingSuggestionsCount() {
    final countExpression = filingSuggestions.id.count();
    final query = selectOnly(filingSuggestions)
      ..addColumns([countExpression])
      ..where(filingSuggestions.status.equals('pending'));

    return query.map((row) => row.read(countExpression) ?? 0).watchSingle();
  }

  /// Insert a new suggestion.
  Future<void> insertSuggestion(FilingSuggestionsCompanion suggestion) {
    return into(filingSuggestions).insert(suggestion);
  }

  /// Accept a suggestion (create record from it).
  Future<bool> acceptSuggestion(String id, String targetRecordId) {
    return (update(filingSuggestions)..where((s) => s.id.equals(id))).write(
      FilingSuggestionsCompanion(
        status: const Value('accepted'),
        targetRecordId: Value(targetRecordId),
        actionedAt: Value(DateTime.now()),
      ),
    ).then((rows) => rows > 0);
  }

  /// Reject a suggestion.
  Future<bool> rejectSuggestion(String id) {
    return (update(filingSuggestions)..where((s) => s.id.equals(id))).write(
      FilingSuggestionsCompanion(
        status: const Value('rejected'),
        actionedAt: Value(DateTime.now()),
      ),
    ).then((rows) => rows > 0);
  }

  /// Mark suggestion as modified (user changed fields).
  Future<bool> modifySuggestion(String id, String targetRecordId) {
    return (update(filingSuggestions)..where((s) => s.id.equals(id))).write(
      FilingSuggestionsCompanion(
        status: const Value('modified'),
        targetRecordId: Value(targetRecordId),
        actionedAt: Value(DateTime.now()),
      ),
    ).then((rows) => rows > 0);
  }

  /// Delete old actioned suggestions (cleanup).
  Future<int> deleteOldSuggestions(Duration maxAge) {
    final cutoff = DateTime.now().subtract(maxAge);
    return (delete(filingSuggestions)
          ..where((s) => s.status.isNotValue('pending'))
          ..where((s) => s.actionedAt.isSmallerThanValue(cutoff)))
        .go();
  }

  /// Hard delete a suggestion.
  Future<int> deleteSuggestion(String id) {
    return (delete(filingSuggestions)..where((s) => s.id.equals(id))).go();
  }
}
