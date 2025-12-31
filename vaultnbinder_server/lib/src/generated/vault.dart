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

/// Represents a user's vault in the system.
/// The server only stores encrypted blobs - never plaintext.
abstract class Vault implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Vault._({
    this.id,
    required this.vaultId,
    this.publicKey,
    this.email,
    required this.keySalt,
    required this.keyVerification,
    required this.createdAt,
    required this.lastAccessedAt,
    bool? isActive,
  }) : isActive = isActive ?? true;

  factory Vault({
    int? id,
    required String vaultId,
    _i2.ByteData? publicKey,
    String? email,
    required _i2.ByteData keySalt,
    required _i2.ByteData keyVerification,
    required DateTime createdAt,
    required DateTime lastAccessedAt,
    bool? isActive,
  }) = _VaultImpl;

  factory Vault.fromJson(Map<String, dynamic> jsonSerialization) {
    return Vault(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      publicKey: jsonSerialization['publicKey'] == null
          ? null
          : _i1.ByteDataJsonExtension.fromJson(jsonSerialization['publicKey']),
      email: jsonSerialization['email'] as String?,
      keySalt: _i1.ByteDataJsonExtension.fromJson(jsonSerialization['keySalt']),
      keyVerification: _i1.ByteDataJsonExtension.fromJson(
        jsonSerialization['keyVerification'],
      ),
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      lastAccessedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastAccessedAt'],
      ),
      isActive: jsonSerialization['isActive'] as bool,
    );
  }

  static final t = VaultTable();

  static const db = VaultRepository._();

  @override
  int? id;

  /// Unique identifier for the vault (derived from seed phrase)
  String vaultId;

  /// Ed25519 public key for challenge-response auth
  _i2.ByteData? publicKey;

  /// User email for account recovery (optional)
  String? email;

  /// Salt used for key derivation (stored for recovery)
  _i2.ByteData keySalt;

  /// Encrypted verification hash to validate password
  _i2.ByteData keyVerification;

  /// When the vault was created
  DateTime createdAt;

  /// Last activity timestamp
  DateTime lastAccessedAt;

  /// Whether the vault is active
  bool isActive;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Vault]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Vault copyWith({
    int? id,
    String? vaultId,
    _i2.ByteData? publicKey,
    String? email,
    _i2.ByteData? keySalt,
    _i2.ByteData? keyVerification,
    DateTime? createdAt,
    DateTime? lastAccessedAt,
    bool? isActive,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Vault',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      if (publicKey != null) 'publicKey': publicKey?.toJson(),
      if (email != null) 'email': email,
      'keySalt': keySalt.toJson(),
      'keyVerification': keyVerification.toJson(),
      'createdAt': createdAt.toJson(),
      'lastAccessedAt': lastAccessedAt.toJson(),
      'isActive': isActive,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Vault',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      if (publicKey != null) 'publicKey': publicKey?.toJson(),
      if (email != null) 'email': email,
      'keySalt': keySalt.toJson(),
      'keyVerification': keyVerification.toJson(),
      'createdAt': createdAt.toJson(),
      'lastAccessedAt': lastAccessedAt.toJson(),
      'isActive': isActive,
    };
  }

  static VaultInclude include() {
    return VaultInclude._();
  }

  static VaultIncludeList includeList({
    _i1.WhereExpressionBuilder<VaultTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<VaultTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<VaultTable>? orderByList,
    VaultInclude? include,
  }) {
    return VaultIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Vault.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Vault.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VaultImpl extends Vault {
  _VaultImpl({
    int? id,
    required String vaultId,
    _i2.ByteData? publicKey,
    String? email,
    required _i2.ByteData keySalt,
    required _i2.ByteData keyVerification,
    required DateTime createdAt,
    required DateTime lastAccessedAt,
    bool? isActive,
  }) : super._(
         id: id,
         vaultId: vaultId,
         publicKey: publicKey,
         email: email,
         keySalt: keySalt,
         keyVerification: keyVerification,
         createdAt: createdAt,
         lastAccessedAt: lastAccessedAt,
         isActive: isActive,
       );

  /// Returns a shallow copy of this [Vault]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Vault copyWith({
    Object? id = _Undefined,
    String? vaultId,
    Object? publicKey = _Undefined,
    Object? email = _Undefined,
    _i2.ByteData? keySalt,
    _i2.ByteData? keyVerification,
    DateTime? createdAt,
    DateTime? lastAccessedAt,
    bool? isActive,
  }) {
    return Vault(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      publicKey: publicKey is _i2.ByteData?
          ? publicKey
          : this.publicKey?.clone(),
      email: email is String? ? email : this.email,
      keySalt: keySalt ?? this.keySalt.clone(),
      keyVerification: keyVerification ?? this.keyVerification.clone(),
      createdAt: createdAt ?? this.createdAt,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

class VaultUpdateTable extends _i1.UpdateTable<VaultTable> {
  VaultUpdateTable(super.table);

  _i1.ColumnValue<String, String> vaultId(String value) => _i1.ColumnValue(
    table.vaultId,
    value,
  );

  _i1.ColumnValue<_i2.ByteData, _i2.ByteData> publicKey(_i2.ByteData? value) =>
      _i1.ColumnValue(
        table.publicKey,
        value,
      );

  _i1.ColumnValue<String, String> email(String? value) => _i1.ColumnValue(
    table.email,
    value,
  );

  _i1.ColumnValue<_i2.ByteData, _i2.ByteData> keySalt(_i2.ByteData value) =>
      _i1.ColumnValue(
        table.keySalt,
        value,
      );

  _i1.ColumnValue<_i2.ByteData, _i2.ByteData> keyVerification(
    _i2.ByteData value,
  ) => _i1.ColumnValue(
    table.keyVerification,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> lastAccessedAt(DateTime value) =>
      _i1.ColumnValue(
        table.lastAccessedAt,
        value,
      );

  _i1.ColumnValue<bool, bool> isActive(bool value) => _i1.ColumnValue(
    table.isActive,
    value,
  );
}

class VaultTable extends _i1.Table<int?> {
  VaultTable({super.tableRelation}) : super(tableName: 'vault') {
    updateTable = VaultUpdateTable(this);
    vaultId = _i1.ColumnString(
      'vaultId',
      this,
    );
    publicKey = _i1.ColumnByteData(
      'publicKey',
      this,
    );
    email = _i1.ColumnString(
      'email',
      this,
    );
    keySalt = _i1.ColumnByteData(
      'keySalt',
      this,
    );
    keyVerification = _i1.ColumnByteData(
      'keyVerification',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
    lastAccessedAt = _i1.ColumnDateTime(
      'lastAccessedAt',
      this,
    );
    isActive = _i1.ColumnBool(
      'isActive',
      this,
      hasDefault: true,
    );
  }

  late final VaultUpdateTable updateTable;

  /// Unique identifier for the vault (derived from seed phrase)
  late final _i1.ColumnString vaultId;

  /// Ed25519 public key for challenge-response auth
  late final _i1.ColumnByteData publicKey;

  /// User email for account recovery (optional)
  late final _i1.ColumnString email;

  /// Salt used for key derivation (stored for recovery)
  late final _i1.ColumnByteData keySalt;

  /// Encrypted verification hash to validate password
  late final _i1.ColumnByteData keyVerification;

  /// When the vault was created
  late final _i1.ColumnDateTime createdAt;

  /// Last activity timestamp
  late final _i1.ColumnDateTime lastAccessedAt;

  /// Whether the vault is active
  late final _i1.ColumnBool isActive;

  @override
  List<_i1.Column> get columns => [
    id,
    vaultId,
    publicKey,
    email,
    keySalt,
    keyVerification,
    createdAt,
    lastAccessedAt,
    isActive,
  ];
}

class VaultInclude extends _i1.IncludeObject {
  VaultInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Vault.t;
}

class VaultIncludeList extends _i1.IncludeList {
  VaultIncludeList._({
    _i1.WhereExpressionBuilder<VaultTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Vault.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Vault.t;
}

class VaultRepository {
  const VaultRepository._();

  /// Returns a list of [Vault]s matching the given query parameters.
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
  Future<List<Vault>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<VaultTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<VaultTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<VaultTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<Vault>(
      where: where?.call(Vault.t),
      orderBy: orderBy?.call(Vault.t),
      orderByList: orderByList?.call(Vault.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [Vault] matching the given query parameters.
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
  Future<Vault?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<VaultTable>? where,
    int? offset,
    _i1.OrderByBuilder<VaultTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<VaultTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<Vault>(
      where: where?.call(Vault.t),
      orderBy: orderBy?.call(Vault.t),
      orderByList: orderByList?.call(Vault.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [Vault] by its [id] or null if no such row exists.
  Future<Vault?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<Vault>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [Vault]s in the list and returns the inserted rows.
  ///
  /// The returned [Vault]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<Vault>> insert(
    _i1.Session session,
    List<Vault> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<Vault>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [Vault] and returns the inserted row.
  ///
  /// The returned [Vault] will have its `id` field set.
  Future<Vault> insertRow(
    _i1.Session session,
    Vault row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Vault>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Vault]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Vault>> update(
    _i1.Session session,
    List<Vault> rows, {
    _i1.ColumnSelections<VaultTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Vault>(
      rows,
      columns: columns?.call(Vault.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Vault]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Vault> updateRow(
    _i1.Session session,
    Vault row, {
    _i1.ColumnSelections<VaultTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Vault>(
      row,
      columns: columns?.call(Vault.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Vault] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Vault?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<VaultUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Vault>(
      id,
      columnValues: columnValues(Vault.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Vault]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Vault>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<VaultUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<VaultTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<VaultTable>? orderBy,
    _i1.OrderByListBuilder<VaultTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Vault>(
      columnValues: columnValues(Vault.t.updateTable),
      where: where(Vault.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Vault.t),
      orderByList: orderByList?.call(Vault.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Vault]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Vault>> delete(
    _i1.Session session,
    List<Vault> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Vault>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Vault].
  Future<Vault> deleteRow(
    _i1.Session session,
    Vault row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Vault>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Vault>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<VaultTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Vault>(
      where: where(Vault.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<VaultTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Vault>(
      where: where?.call(Vault.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
