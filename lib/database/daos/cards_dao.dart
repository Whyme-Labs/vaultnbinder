import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/cards_table.dart';
import '../tables/canvas_positions_table.dart';

part 'cards_dao.g.dart';

/// DAO for card operations.
@DriftAccessor(tables: [Cards, CanvasPositions])
class CardsDao extends DatabaseAccessor<AppDatabase> with _$CardsDaoMixin {
  CardsDao(super.db);

  /// Get all non-deleted cards.
  Future<List<Card>> getAllCards() {
    return (select(cards)..where((c) => c.isDeleted.equals(false))).get();
  }

  /// Get a card by ID.
  Future<Card?> getCardById(String id) {
    return (select(cards)..where((c) => c.id.equals(id))).getSingleOrNull();
  }

  /// Get cards by filing status.
  Future<List<Card>> getCardsByFilingStatus(String status) {
    return (select(cards)
          ..where((c) => c.isDeleted.equals(false))
          ..where((c) => c.filingStatus.equals(status)))
        .get();
  }

  /// Get unfiled cards for the Filing Tray.
  Future<List<Card>> getUnfiledCards() {
    return getCardsByFilingStatus('unfiled');
  }

  /// Get cards ordered by creation date (newest first).
  Future<List<Card>> getCardsOrderedByDate({int? limit}) {
    var query = select(cards)
      ..where((c) => c.isDeleted.equals(false))
      ..orderBy([(c) => OrderingTerm.desc(c.createdAt)]);

    if (limit != null) {
      query = query..limit(limit);
    }

    return query.get();
  }

  /// Watch all non-deleted cards.
  Stream<List<Card>> watchAllCards() {
    return (select(cards)
          ..where((c) => c.isDeleted.equals(false))
          ..orderBy([(c) => OrderingTerm.desc(c.createdAt)]))
        .watch();
  }

  /// Watch unfiled cards.
  Stream<List<Card>> watchUnfiledCards() {
    return (select(cards)
          ..where((c) => c.isDeleted.equals(false))
          ..where((c) => c.filingStatus.equals('unfiled'))
          ..orderBy([(c) => OrderingTerm.desc(c.createdAt)]))
        .watch();
  }

  /// Insert a new card.
  Future<void> insertCard(CardsCompanion card) {
    return into(cards).insert(card);
  }

  /// Update a card.
  Future<bool> updateCard(String id, CardsCompanion card) {
    return (update(cards)..where((c) => c.id.equals(id))).write(card).then(
          (rows) => rows > 0,
        );
  }

  /// Soft delete a card.
  Future<bool> deleteCard(String id) {
    return updateCard(
      id,
      CardsCompanion(
        isDeleted: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Hard delete a card (use with caution).
  Future<int> hardDeleteCard(String id) {
    return (delete(cards)..where((c) => c.id.equals(id))).go();
  }

  /// Update card filing status.
  Future<bool> updateFilingStatus(String id, String status) {
    return updateCard(
      id,
      CardsCompanion(
        filingStatus: Value(status),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  // ============================================================
  // CANVAS POSITIONS
  // ============================================================

  /// Get canvas position for a card.
  Future<CanvasPosition?> getCanvasPosition(String cardId) {
    return (select(canvasPositions)..where((p) => p.cardId.equals(cardId)))
        .getSingleOrNull();
  }

  /// Get all canvas positions.
  Future<List<CanvasPosition>> getAllCanvasPositions() {
    return select(canvasPositions).get();
  }

  /// Watch all canvas positions.
  Stream<List<CanvasPosition>> watchAllCanvasPositions() {
    return select(canvasPositions).watch();
  }

  /// Upsert canvas position.
  Future<void> upsertCanvasPosition(CanvasPositionsCompanion position) {
    return into(canvasPositions).insertOnConflictUpdate(position);
  }

  /// Delete canvas position.
  Future<int> deleteCanvasPosition(String cardId) {
    return (delete(canvasPositions)..where((p) => p.cardId.equals(cardId)))
        .go();
  }

  /// Get cards with their canvas positions.
  Future<List<CardWithPosition>> getCardsWithPositions() async {
    final query = select(cards).join([
      leftOuterJoin(
        canvasPositions,
        canvasPositions.cardId.equalsExp(cards.id),
      ),
    ])
      ..where(cards.isDeleted.equals(false));

    final results = await query.get();

    return results.map((row) {
      return CardWithPosition(
        card: row.readTable(cards),
        position: row.readTableOrNull(canvasPositions),
      );
    }).toList();
  }

  /// Watch cards with their canvas positions.
  Stream<List<CardWithPosition>> watchCardsWithPositions() {
    final query = select(cards).join([
      leftOuterJoin(
        canvasPositions,
        canvasPositions.cardId.equalsExp(cards.id),
      ),
    ])
      ..where(cards.isDeleted.equals(false));

    return query.watch().map((rows) {
      return rows.map((row) {
        return CardWithPosition(
          card: row.readTable(cards),
          position: row.readTableOrNull(canvasPositions),
        );
      }).toList();
    });
  }
}

/// Card with its optional canvas position.
class CardWithPosition {
  final Card card;
  final CanvasPosition? position;

  CardWithPosition({
    required this.card,
    this.position,
  });
}
