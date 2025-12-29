import 'package:drift/drift.dart';

/// Canvas positions for freeform card layout.
///
/// Stores the position and dimensions of cards on the Canvas view.
class CanvasPositions extends Table {
  /// Card ID (foreign key to cards table)
  TextColumn get cardId => text()();

  /// X coordinate on canvas
  RealColumn get positionX => real().withDefault(const Constant(0.0))();

  /// Y coordinate on canvas
  RealColumn get positionY => real().withDefault(const Constant(0.0))();

  /// Width of the card on canvas
  RealColumn get width => real().withDefault(const Constant(200.0))();

  /// Height of the card on canvas (null = auto)
  RealColumn get height => real().nullable()();

  /// Z-index for layering
  IntColumn get zIndex => integer().withDefault(const Constant(0))();

  /// Last modified timestamp
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {cardId};
}
