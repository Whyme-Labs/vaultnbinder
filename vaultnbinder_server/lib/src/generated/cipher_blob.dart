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

/// Encrypted data blob for sync.
/// The server never sees plaintext - only ciphertext.
abstract class CipherBlob
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  CipherBlob._({
    this.id,
    required this.vaultId,
    required this.objectId,
    required this.objectType,
    required this.ciphertext,
    required this.encryptedDek,
    required this.version,
    required this.lastModified,
    required this.lastModifiedBy,
    bool? isDeleted,
  }) : isDeleted = isDeleted ?? false;

  factory CipherBlob({
    int? id,
    required String vaultId,
    required String objectId,
    required String objectType,
    required _i2.ByteData ciphertext,
    required _i2.ByteData encryptedDek,
    required int version,
    required DateTime lastModified,
    required String lastModifiedBy,
    bool? isDeleted,
  }) = _CipherBlobImpl;

  factory CipherBlob.fromJson(Map<String, dynamic> jsonSerialization) {
    return CipherBlob(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      objectId: jsonSerialization['objectId'] as String,
      objectType: jsonSerialization['objectType'] as String,
      ciphertext: _i1.ByteDataJsonExtension.fromJson(
        jsonSerialization['ciphertext'],
      ),
      encryptedDek: _i1.ByteDataJsonExtension.fromJson(
        jsonSerialization['encryptedDek'],
      ),
      version: jsonSerialization['version'] as int,
      lastModified: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastModified'],
      ),
      lastModifiedBy: jsonSerialization['lastModifiedBy'] as String,
      isDeleted: jsonSerialization['isDeleted'] as bool,
    );
  }

  static final t = CipherBlobTable();

  static const db = CipherBlobRepository._();

  @override
  int? id;

  /// Reference to the vault
  String vaultId;

  /// Unique object identifier (from client)
  String objectId;

  /// Type of object (card, record, attachment, life_log_entry, link)
  String objectType;

  /// Encrypted content (XChaCha20-Poly1305)
  _i2.ByteData ciphertext;

  /// Encrypted DEK (wrapped with vault root key)
  _i2.ByteData encryptedDek;

  /// Version number for conflict detection
  int version;

  /// When this blob was last modified
  DateTime lastModified;

  /// Device ID that made this change
  String lastModifiedBy;

  /// Whether this object has been soft-deleted
  bool isDeleted;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [CipherBlob]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CipherBlob copyWith({
    int? id,
    String? vaultId,
    String? objectId,
    String? objectType,
    _i2.ByteData? ciphertext,
    _i2.ByteData? encryptedDek,
    int? version,
    DateTime? lastModified,
    String? lastModifiedBy,
    bool? isDeleted,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CipherBlob',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'objectId': objectId,
      'objectType': objectType,
      'ciphertext': ciphertext.toJson(),
      'encryptedDek': encryptedDek.toJson(),
      'version': version,
      'lastModified': lastModified.toJson(),
      'lastModifiedBy': lastModifiedBy,
      'isDeleted': isDeleted,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CipherBlob',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'objectId': objectId,
      'objectType': objectType,
      'ciphertext': ciphertext.toJson(),
      'encryptedDek': encryptedDek.toJson(),
      'version': version,
      'lastModified': lastModified.toJson(),
      'lastModifiedBy': lastModifiedBy,
      'isDeleted': isDeleted,
    };
  }

  static CipherBlobInclude include() {
    return CipherBlobInclude._();
  }

  static CipherBlobIncludeList includeList({
    _i1.WhereExpressionBuilder<CipherBlobTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CipherBlobTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CipherBlobTable>? orderByList,
    CipherBlobInclude? include,
  }) {
    return CipherBlobIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CipherBlob.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(CipherBlob.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CipherBlobImpl extends CipherBlob {
  _CipherBlobImpl({
    int? id,
    required String vaultId,
    required String objectId,
    required String objectType,
    required _i2.ByteData ciphertext,
    required _i2.ByteData encryptedDek,
    required int version,
    required DateTime lastModified,
    required String lastModifiedBy,
    bool? isDeleted,
  }) : super._(
         id: id,
         vaultId: vaultId,
         objectId: objectId,
         objectType: objectType,
         ciphertext: ciphertext,
         encryptedDek: encryptedDek,
         version: version,
         lastModified: lastModified,
         lastModifiedBy: lastModifiedBy,
         isDeleted: isDeleted,
       );

  /// Returns a shallow copy of this [CipherBlob]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CipherBlob copyWith({
    Object? id = _Undefined,
    String? vaultId,
    String? objectId,
    String? objectType,
    _i2.ByteData? ciphertext,
    _i2.ByteData? encryptedDek,
    int? version,
    DateTime? lastModified,
    String? lastModifiedBy,
    bool? isDeleted,
  }) {
    return CipherBlob(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      objectId: objectId ?? this.objectId,
      objectType: objectType ?? this.objectType,
      ciphertext: ciphertext ?? this.ciphertext.clone(),
      encryptedDek: encryptedDek ?? this.encryptedDek.clone(),
      version: version ?? this.version,
      lastModified: lastModified ?? this.lastModified,
      lastModifiedBy: lastModifiedBy ?? this.lastModifiedBy,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}

class CipherBlobUpdateTable extends _i1.UpdateTable<CipherBlobTable> {
  CipherBlobUpdateTable(super.table);

  _i1.ColumnValue<String, String> vaultId(String value) => _i1.ColumnValue(
    table.vaultId,
    value,
  );

  _i1.ColumnValue<String, String> objectId(String value) => _i1.ColumnValue(
    table.objectId,
    value,
  );

  _i1.ColumnValue<String, String> objectType(String value) => _i1.ColumnValue(
    table.objectType,
    value,
  );

  _i1.ColumnValue<_i2.ByteData, _i2.ByteData> ciphertext(_i2.ByteData value) =>
      _i1.ColumnValue(
        table.ciphertext,
        value,
      );

  _i1.ColumnValue<_i2.ByteData, _i2.ByteData> encryptedDek(
    _i2.ByteData value,
  ) => _i1.ColumnValue(
    table.encryptedDek,
    value,
  );

  _i1.ColumnValue<int, int> version(int value) => _i1.ColumnValue(
    table.version,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> lastModified(DateTime value) =>
      _i1.ColumnValue(
        table.lastModified,
        value,
      );

  _i1.ColumnValue<String, String> lastModifiedBy(String value) =>
      _i1.ColumnValue(
        table.lastModifiedBy,
        value,
      );

  _i1.ColumnValue<bool, bool> isDeleted(bool value) => _i1.ColumnValue(
    table.isDeleted,
    value,
  );
}

class CipherBlobTable extends _i1.Table<int?> {
  CipherBlobTable({super.tableRelation}) : super(tableName: 'cipher_blob') {
    updateTable = CipherBlobUpdateTable(this);
    vaultId = _i1.ColumnString(
      'vaultId',
      this,
    );
    objectId = _i1.ColumnString(
      'objectId',
      this,
    );
    objectType = _i1.ColumnString(
      'objectType',
      this,
    );
    ciphertext = _i1.ColumnByteData(
      'ciphertext',
      this,
    );
    encryptedDek = _i1.ColumnByteData(
      'encryptedDek',
      this,
    );
    version = _i1.ColumnInt(
      'version',
      this,
    );
    lastModified = _i1.ColumnDateTime(
      'lastModified',
      this,
    );
    lastModifiedBy = _i1.ColumnString(
      'lastModifiedBy',
      this,
    );
    isDeleted = _i1.ColumnBool(
      'isDeleted',
      this,
      hasDefault: true,
    );
  }

  late final CipherBlobUpdateTable updateTable;

  /// Reference to the vault
  late final _i1.ColumnString vaultId;

  /// Unique object identifier (from client)
  late final _i1.ColumnString objectId;

  /// Type of object (card, record, attachment, life_log_entry, link)
  late final _i1.ColumnString objectType;

  /// Encrypted content (XChaCha20-Poly1305)
  late final _i1.ColumnByteData ciphertext;

  /// Encrypted DEK (wrapped with vault root key)
  late final _i1.ColumnByteData encryptedDek;

  /// Version number for conflict detection
  late final _i1.ColumnInt version;

  /// When this blob was last modified
  late final _i1.ColumnDateTime lastModified;

  /// Device ID that made this change
  late final _i1.ColumnString lastModifiedBy;

  /// Whether this object has been soft-deleted
  late final _i1.ColumnBool isDeleted;

  @override
  List<_i1.Column> get columns => [
    id,
    vaultId,
    objectId,
    objectType,
    ciphertext,
    encryptedDek,
    version,
    lastModified,
    lastModifiedBy,
    isDeleted,
  ];
}

class CipherBlobInclude extends _i1.IncludeObject {
  CipherBlobInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => CipherBlob.t;
}

class CipherBlobIncludeList extends _i1.IncludeList {
  CipherBlobIncludeList._({
    _i1.WhereExpressionBuilder<CipherBlobTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CipherBlob.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => CipherBlob.t;
}

class CipherBlobRepository {
  const CipherBlobRepository._();

  /// Returns a list of [CipherBlob]s matching the given query parameters.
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
  Future<List<CipherBlob>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<CipherBlobTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CipherBlobTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CipherBlobTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<CipherBlob>(
      where: where?.call(CipherBlob.t),
      orderBy: orderBy?.call(CipherBlob.t),
      orderByList: orderByList?.call(CipherBlob.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [CipherBlob] matching the given query parameters.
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
  Future<CipherBlob?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<CipherBlobTable>? where,
    int? offset,
    _i1.OrderByBuilder<CipherBlobTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CipherBlobTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<CipherBlob>(
      where: where?.call(CipherBlob.t),
      orderBy: orderBy?.call(CipherBlob.t),
      orderByList: orderByList?.call(CipherBlob.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [CipherBlob] by its [id] or null if no such row exists.
  Future<CipherBlob?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<CipherBlob>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [CipherBlob]s in the list and returns the inserted rows.
  ///
  /// The returned [CipherBlob]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<CipherBlob>> insert(
    _i1.Session session,
    List<CipherBlob> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<CipherBlob>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [CipherBlob] and returns the inserted row.
  ///
  /// The returned [CipherBlob] will have its `id` field set.
  Future<CipherBlob> insertRow(
    _i1.Session session,
    CipherBlob row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<CipherBlob>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [CipherBlob]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<CipherBlob>> update(
    _i1.Session session,
    List<CipherBlob> rows, {
    _i1.ColumnSelections<CipherBlobTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<CipherBlob>(
      rows,
      columns: columns?.call(CipherBlob.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CipherBlob]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CipherBlob> updateRow(
    _i1.Session session,
    CipherBlob row, {
    _i1.ColumnSelections<CipherBlobTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<CipherBlob>(
      row,
      columns: columns?.call(CipherBlob.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CipherBlob] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CipherBlob?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<CipherBlobUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<CipherBlob>(
      id,
      columnValues: columnValues(CipherBlob.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CipherBlob]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<CipherBlob>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<CipherBlobUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<CipherBlobTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CipherBlobTable>? orderBy,
    _i1.OrderByListBuilder<CipherBlobTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<CipherBlob>(
      columnValues: columnValues(CipherBlob.t.updateTable),
      where: where(CipherBlob.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CipherBlob.t),
      orderByList: orderByList?.call(CipherBlob.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [CipherBlob]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<CipherBlob>> delete(
    _i1.Session session,
    List<CipherBlob> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<CipherBlob>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [CipherBlob].
  Future<CipherBlob> deleteRow(
    _i1.Session session,
    CipherBlob row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CipherBlob>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<CipherBlob>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<CipherBlobTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<CipherBlob>(
      where: where(CipherBlob.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<CipherBlobTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<CipherBlob>(
      where: where?.call(CipherBlob.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
