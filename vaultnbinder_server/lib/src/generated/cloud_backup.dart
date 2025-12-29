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
import 'dart:typed_data' as _i2;

/// Cloud backup metadata and storage.
abstract class CloudBackup
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  CloudBackup._({
    this.id,
    required this.vaultId,
    required this.backupId,
    required this.createdAt,
    required this.createdByDevice,
    required this.sizeBytes,
    required this.encryptedData,
    int? formatVersion,
    this.label,
  }) : formatVersion = formatVersion ?? 1;

  factory CloudBackup({
    int? id,
    required String vaultId,
    required String backupId,
    required DateTime createdAt,
    required String createdByDevice,
    required int sizeBytes,
    required _i2.ByteData encryptedData,
    int? formatVersion,
    String? label,
  }) = _CloudBackupImpl;

  factory CloudBackup.fromJson(Map<String, dynamic> jsonSerialization) {
    return CloudBackup(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      backupId: jsonSerialization['backupId'] as String,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      createdByDevice: jsonSerialization['createdByDevice'] as String,
      sizeBytes: jsonSerialization['sizeBytes'] as int,
      encryptedData: _i1.ByteDataJsonExtension.fromJson(
        jsonSerialization['encryptedData'],
      ),
      formatVersion: jsonSerialization['formatVersion'] as int,
      label: jsonSerialization['label'] as String?,
    );
  }

  static final t = CloudBackupTable();

  static const db = CloudBackupRepository._();

  @override
  int? id;

  /// Reference to the vault
  String vaultId;

  /// Unique backup identifier
  String backupId;

  /// When the backup was created
  DateTime createdAt;

  /// Device that created the backup
  String createdByDevice;

  /// Size of the backup in bytes
  int sizeBytes;

  /// Encrypted backup data (full vault snapshot)
  _i2.ByteData encryptedData;

  /// Backup format version
  int formatVersion;

  /// Optional description/label
  String? label;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [CloudBackup]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CloudBackup copyWith({
    int? id,
    String? vaultId,
    String? backupId,
    DateTime? createdAt,
    String? createdByDevice,
    int? sizeBytes,
    _i2.ByteData? encryptedData,
    int? formatVersion,
    String? label,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CloudBackup',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'backupId': backupId,
      'createdAt': createdAt.toJson(),
      'createdByDevice': createdByDevice,
      'sizeBytes': sizeBytes,
      'encryptedData': encryptedData.toJson(),
      'formatVersion': formatVersion,
      if (label != null) 'label': label,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CloudBackup',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'backupId': backupId,
      'createdAt': createdAt.toJson(),
      'createdByDevice': createdByDevice,
      'sizeBytes': sizeBytes,
      'encryptedData': encryptedData.toJson(),
      'formatVersion': formatVersion,
      if (label != null) 'label': label,
    };
  }

  static CloudBackupInclude include() {
    return CloudBackupInclude._();
  }

  static CloudBackupIncludeList includeList({
    _i1.WhereExpressionBuilder<CloudBackupTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CloudBackupTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CloudBackupTable>? orderByList,
    CloudBackupInclude? include,
  }) {
    return CloudBackupIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CloudBackup.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(CloudBackup.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CloudBackupImpl extends CloudBackup {
  _CloudBackupImpl({
    int? id,
    required String vaultId,
    required String backupId,
    required DateTime createdAt,
    required String createdByDevice,
    required int sizeBytes,
    required _i2.ByteData encryptedData,
    int? formatVersion,
    String? label,
  }) : super._(
         id: id,
         vaultId: vaultId,
         backupId: backupId,
         createdAt: createdAt,
         createdByDevice: createdByDevice,
         sizeBytes: sizeBytes,
         encryptedData: encryptedData,
         formatVersion: formatVersion,
         label: label,
       );

  /// Returns a shallow copy of this [CloudBackup]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CloudBackup copyWith({
    Object? id = _Undefined,
    String? vaultId,
    String? backupId,
    DateTime? createdAt,
    String? createdByDevice,
    int? sizeBytes,
    _i2.ByteData? encryptedData,
    int? formatVersion,
    Object? label = _Undefined,
  }) {
    return CloudBackup(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      backupId: backupId ?? this.backupId,
      createdAt: createdAt ?? this.createdAt,
      createdByDevice: createdByDevice ?? this.createdByDevice,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      encryptedData: encryptedData ?? this.encryptedData.clone(),
      formatVersion: formatVersion ?? this.formatVersion,
      label: label is String? ? label : this.label,
    );
  }
}

class CloudBackupUpdateTable extends _i1.UpdateTable<CloudBackupTable> {
  CloudBackupUpdateTable(super.table);

  _i1.ColumnValue<String, String> vaultId(String value) => _i1.ColumnValue(
    table.vaultId,
    value,
  );

  _i1.ColumnValue<String, String> backupId(String value) => _i1.ColumnValue(
    table.backupId,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );

  _i1.ColumnValue<String, String> createdByDevice(String value) =>
      _i1.ColumnValue(
        table.createdByDevice,
        value,
      );

  _i1.ColumnValue<int, int> sizeBytes(int value) => _i1.ColumnValue(
    table.sizeBytes,
    value,
  );

  _i1.ColumnValue<_i2.ByteData, _i2.ByteData> encryptedData(
    _i2.ByteData value,
  ) => _i1.ColumnValue(
    table.encryptedData,
    value,
  );

  _i1.ColumnValue<int, int> formatVersion(int value) => _i1.ColumnValue(
    table.formatVersion,
    value,
  );

  _i1.ColumnValue<String, String> label(String? value) => _i1.ColumnValue(
    table.label,
    value,
  );
}

class CloudBackupTable extends _i1.Table<int?> {
  CloudBackupTable({super.tableRelation}) : super(tableName: 'cloud_backup') {
    updateTable = CloudBackupUpdateTable(this);
    vaultId = _i1.ColumnString(
      'vaultId',
      this,
    );
    backupId = _i1.ColumnString(
      'backupId',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
    createdByDevice = _i1.ColumnString(
      'createdByDevice',
      this,
    );
    sizeBytes = _i1.ColumnInt(
      'sizeBytes',
      this,
    );
    encryptedData = _i1.ColumnByteData(
      'encryptedData',
      this,
    );
    formatVersion = _i1.ColumnInt(
      'formatVersion',
      this,
      hasDefault: true,
    );
    label = _i1.ColumnString(
      'label',
      this,
    );
  }

  late final CloudBackupUpdateTable updateTable;

  /// Reference to the vault
  late final _i1.ColumnString vaultId;

  /// Unique backup identifier
  late final _i1.ColumnString backupId;

  /// When the backup was created
  late final _i1.ColumnDateTime createdAt;

  /// Device that created the backup
  late final _i1.ColumnString createdByDevice;

  /// Size of the backup in bytes
  late final _i1.ColumnInt sizeBytes;

  /// Encrypted backup data (full vault snapshot)
  late final _i1.ColumnByteData encryptedData;

  /// Backup format version
  late final _i1.ColumnInt formatVersion;

  /// Optional description/label
  late final _i1.ColumnString label;

  @override
  List<_i1.Column> get columns => [
    id,
    vaultId,
    backupId,
    createdAt,
    createdByDevice,
    sizeBytes,
    encryptedData,
    formatVersion,
    label,
  ];
}

class CloudBackupInclude extends _i1.IncludeObject {
  CloudBackupInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => CloudBackup.t;
}

class CloudBackupIncludeList extends _i1.IncludeList {
  CloudBackupIncludeList._({
    _i1.WhereExpressionBuilder<CloudBackupTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CloudBackup.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => CloudBackup.t;
}

class CloudBackupRepository {
  const CloudBackupRepository._();

  /// Returns a list of [CloudBackup]s matching the given query parameters.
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
  Future<List<CloudBackup>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<CloudBackupTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CloudBackupTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CloudBackupTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<CloudBackup>(
      where: where?.call(CloudBackup.t),
      orderBy: orderBy?.call(CloudBackup.t),
      orderByList: orderByList?.call(CloudBackup.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [CloudBackup] matching the given query parameters.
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
  Future<CloudBackup?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<CloudBackupTable>? where,
    int? offset,
    _i1.OrderByBuilder<CloudBackupTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CloudBackupTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<CloudBackup>(
      where: where?.call(CloudBackup.t),
      orderBy: orderBy?.call(CloudBackup.t),
      orderByList: orderByList?.call(CloudBackup.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [CloudBackup] by its [id] or null if no such row exists.
  Future<CloudBackup?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<CloudBackup>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [CloudBackup]s in the list and returns the inserted rows.
  ///
  /// The returned [CloudBackup]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<CloudBackup>> insert(
    _i1.Session session,
    List<CloudBackup> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<CloudBackup>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [CloudBackup] and returns the inserted row.
  ///
  /// The returned [CloudBackup] will have its `id` field set.
  Future<CloudBackup> insertRow(
    _i1.Session session,
    CloudBackup row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<CloudBackup>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [CloudBackup]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<CloudBackup>> update(
    _i1.Session session,
    List<CloudBackup> rows, {
    _i1.ColumnSelections<CloudBackupTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<CloudBackup>(
      rows,
      columns: columns?.call(CloudBackup.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CloudBackup]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CloudBackup> updateRow(
    _i1.Session session,
    CloudBackup row, {
    _i1.ColumnSelections<CloudBackupTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<CloudBackup>(
      row,
      columns: columns?.call(CloudBackup.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CloudBackup] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CloudBackup?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<CloudBackupUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<CloudBackup>(
      id,
      columnValues: columnValues(CloudBackup.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CloudBackup]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<CloudBackup>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<CloudBackupUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<CloudBackupTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CloudBackupTable>? orderBy,
    _i1.OrderByListBuilder<CloudBackupTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<CloudBackup>(
      columnValues: columnValues(CloudBackup.t.updateTable),
      where: where(CloudBackup.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CloudBackup.t),
      orderByList: orderByList?.call(CloudBackup.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [CloudBackup]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<CloudBackup>> delete(
    _i1.Session session,
    List<CloudBackup> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<CloudBackup>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [CloudBackup].
  Future<CloudBackup> deleteRow(
    _i1.Session session,
    CloudBackup row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CloudBackup>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<CloudBackup>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<CloudBackupTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<CloudBackup>(
      where: where(CloudBackup.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<CloudBackupTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<CloudBackup>(
      where: where?.call(CloudBackup.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
