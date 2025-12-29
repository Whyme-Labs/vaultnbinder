/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/serverpod.dart' as _i1;

/// Tracks sync state for each device.
abstract class SyncCheckpoint
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  SyncCheckpoint._({
    this.id,
    required this.vaultId,
    required this.deviceId,
    required this.lastSyncAt,
    this.vectorClock,
    int? lastSyncCount,
  }) : lastSyncCount = lastSyncCount ?? 0;

  factory SyncCheckpoint({
    int? id,
    required String vaultId,
    required String deviceId,
    required DateTime lastSyncAt,
    String? vectorClock,
    int? lastSyncCount,
  }) = _SyncCheckpointImpl;

  factory SyncCheckpoint.fromJson(Map<String, dynamic> jsonSerialization) {
    return SyncCheckpoint(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      deviceId: jsonSerialization['deviceId'] as String,
      lastSyncAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastSyncAt'],
      ),
      vectorClock: jsonSerialization['vectorClock'] as String?,
      lastSyncCount: jsonSerialization['lastSyncCount'] as int,
    );
  }

  static final t = SyncCheckpointTable();

  static const db = SyncCheckpointRepository._();

  @override
  int? id;

  /// Reference to the vault
  String vaultId;

  /// Reference to the device
  String deviceId;

  /// Last successful sync timestamp
  DateTime lastSyncAt;

  /// Vector clock for conflict resolution (JSON string)
  String? vectorClock;

  /// Number of objects synced in last operation
  int lastSyncCount;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [SyncCheckpoint]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  SyncCheckpoint copyWith({
    int? id,
    String? vaultId,
    String? deviceId,
    DateTime? lastSyncAt,
    String? vectorClock,
    int? lastSyncCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SyncCheckpoint',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'deviceId': deviceId,
      'lastSyncAt': lastSyncAt.toJson(),
      if (vectorClock != null) 'vectorClock': vectorClock,
      'lastSyncCount': lastSyncCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SyncCheckpoint',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'deviceId': deviceId,
      'lastSyncAt': lastSyncAt.toJson(),
      if (vectorClock != null) 'vectorClock': vectorClock,
      'lastSyncCount': lastSyncCount,
    };
  }

  static SyncCheckpointInclude include() {
    return SyncCheckpointInclude._();
  }

  static SyncCheckpointIncludeList includeList({
    _i1.WhereExpressionBuilder<SyncCheckpointTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<SyncCheckpointTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<SyncCheckpointTable>? orderByList,
    SyncCheckpointInclude? include,
  }) {
    return SyncCheckpointIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SyncCheckpoint.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(SyncCheckpoint.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SyncCheckpointImpl extends SyncCheckpoint {
  _SyncCheckpointImpl({
    int? id,
    required String vaultId,
    required String deviceId,
    required DateTime lastSyncAt,
    String? vectorClock,
    int? lastSyncCount,
  }) : super._(
         id: id,
         vaultId: vaultId,
         deviceId: deviceId,
         lastSyncAt: lastSyncAt,
         vectorClock: vectorClock,
         lastSyncCount: lastSyncCount,
       );

  /// Returns a shallow copy of this [SyncCheckpoint]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  SyncCheckpoint copyWith({
    Object? id = _Undefined,
    String? vaultId,
    String? deviceId,
    DateTime? lastSyncAt,
    Object? vectorClock = _Undefined,
    int? lastSyncCount,
  }) {
    return SyncCheckpoint(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      deviceId: deviceId ?? this.deviceId,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      vectorClock: vectorClock is String? ? vectorClock : this.vectorClock,
      lastSyncCount: lastSyncCount ?? this.lastSyncCount,
    );
  }
}

class SyncCheckpointUpdateTable extends _i1.UpdateTable<SyncCheckpointTable> {
  SyncCheckpointUpdateTable(super.table);

  _i1.ColumnValue<String, String> vaultId(String value) => _i1.ColumnValue(
    table.vaultId,
    value,
  );

  _i1.ColumnValue<String, String> deviceId(String value) => _i1.ColumnValue(
    table.deviceId,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> lastSyncAt(DateTime value) =>
      _i1.ColumnValue(
        table.lastSyncAt,
        value,
      );

  _i1.ColumnValue<String, String> vectorClock(String? value) => _i1.ColumnValue(
    table.vectorClock,
    value,
  );

  _i1.ColumnValue<int, int> lastSyncCount(int value) => _i1.ColumnValue(
    table.lastSyncCount,
    value,
  );
}

class SyncCheckpointTable extends _i1.Table<int?> {
  SyncCheckpointTable({super.tableRelation})
    : super(tableName: 'sync_checkpoint') {
    updateTable = SyncCheckpointUpdateTable(this);
    vaultId = _i1.ColumnString(
      'vaultId',
      this,
    );
    deviceId = _i1.ColumnString(
      'deviceId',
      this,
    );
    lastSyncAt = _i1.ColumnDateTime(
      'lastSyncAt',
      this,
    );
    vectorClock = _i1.ColumnString(
      'vectorClock',
      this,
    );
    lastSyncCount = _i1.ColumnInt(
      'lastSyncCount',
      this,
      hasDefault: true,
    );
  }

  late final SyncCheckpointUpdateTable updateTable;

  /// Reference to the vault
  late final _i1.ColumnString vaultId;

  /// Reference to the device
  late final _i1.ColumnString deviceId;

  /// Last successful sync timestamp
  late final _i1.ColumnDateTime lastSyncAt;

  /// Vector clock for conflict resolution (JSON string)
  late final _i1.ColumnString vectorClock;

  /// Number of objects synced in last operation
  late final _i1.ColumnInt lastSyncCount;

  @override
  List<_i1.Column> get columns => [
    id,
    vaultId,
    deviceId,
    lastSyncAt,
    vectorClock,
    lastSyncCount,
  ];
}

class SyncCheckpointInclude extends _i1.IncludeObject {
  SyncCheckpointInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => SyncCheckpoint.t;
}

class SyncCheckpointIncludeList extends _i1.IncludeList {
  SyncCheckpointIncludeList._({
    _i1.WhereExpressionBuilder<SyncCheckpointTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SyncCheckpoint.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => SyncCheckpoint.t;
}

class SyncCheckpointRepository {
  const SyncCheckpointRepository._();

  /// Returns a list of [SyncCheckpoint]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<SyncCheckpoint>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<SyncCheckpointTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<SyncCheckpointTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<SyncCheckpointTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<SyncCheckpoint>(
      where: where?.call(SyncCheckpoint.t),
      orderBy: orderBy?.call(SyncCheckpoint.t),
      orderByList: orderByList?.call(SyncCheckpoint.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [SyncCheckpoint] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<SyncCheckpoint?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<SyncCheckpointTable>? where,
    int? offset,
    _i1.OrderByBuilder<SyncCheckpointTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<SyncCheckpointTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<SyncCheckpoint>(
      where: where?.call(SyncCheckpoint.t),
      orderBy: orderBy?.call(SyncCheckpoint.t),
      orderByList: orderByList?.call(SyncCheckpoint.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [SyncCheckpoint] by its [id] or null if no such row exists.
  Future<SyncCheckpoint?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<SyncCheckpoint>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [SyncCheckpoint]s in the list and returns the inserted rows.
  ///
  /// The returned [SyncCheckpoint]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<SyncCheckpoint>> insert(
    _i1.Session session,
    List<SyncCheckpoint> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<SyncCheckpoint>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [SyncCheckpoint] and returns the inserted row.
  ///
  /// The returned [SyncCheckpoint] will have its `id` field set.
  Future<SyncCheckpoint> insertRow(
    _i1.Session session,
    SyncCheckpoint row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<SyncCheckpoint>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [SyncCheckpoint]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<SyncCheckpoint>> update(
    _i1.Session session,
    List<SyncCheckpoint> rows, {
    _i1.ColumnSelections<SyncCheckpointTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<SyncCheckpoint>(
      rows,
      columns: columns?.call(SyncCheckpoint.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SyncCheckpoint]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SyncCheckpoint> updateRow(
    _i1.Session session,
    SyncCheckpoint row, {
    _i1.ColumnSelections<SyncCheckpointTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<SyncCheckpoint>(
      row,
      columns: columns?.call(SyncCheckpoint.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SyncCheckpoint] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SyncCheckpoint?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<SyncCheckpointUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<SyncCheckpoint>(
      id,
      columnValues: columnValues(SyncCheckpoint.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SyncCheckpoint]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<SyncCheckpoint>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<SyncCheckpointUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<SyncCheckpointTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<SyncCheckpointTable>? orderBy,
    _i1.OrderByListBuilder<SyncCheckpointTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<SyncCheckpoint>(
      columnValues: columnValues(SyncCheckpoint.t.updateTable),
      where: where(SyncCheckpoint.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SyncCheckpoint.t),
      orderByList: orderByList?.call(SyncCheckpoint.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [SyncCheckpoint]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<SyncCheckpoint>> delete(
    _i1.Session session,
    List<SyncCheckpoint> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<SyncCheckpoint>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [SyncCheckpoint].
  Future<SyncCheckpoint> deleteRow(
    _i1.Session session,
    SyncCheckpoint row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SyncCheckpoint>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<SyncCheckpoint>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<SyncCheckpointTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<SyncCheckpoint>(
      where: where(SyncCheckpoint.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<SyncCheckpointTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<SyncCheckpoint>(
      where: where?.call(SyncCheckpoint.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
