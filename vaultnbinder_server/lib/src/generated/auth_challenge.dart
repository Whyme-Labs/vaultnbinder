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

/// Represents an authentication challenge for permissionless auth.
/// Client signs this challenge with their Ed25519 private key.
abstract class AuthChallenge
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  AuthChallenge._({
    this.id,
    required this.vaultId,
    required this.deviceId,
    required this.challenge,
    required this.expiresAt,
    bool? isUsed,
    required this.createdAt,
  }) : isUsed = isUsed ?? false;

  factory AuthChallenge({
    int? id,
    required String vaultId,
    required String deviceId,
    required _i2.ByteData challenge,
    required DateTime expiresAt,
    bool? isUsed,
    required DateTime createdAt,
  }) = _AuthChallengeImpl;

  factory AuthChallenge.fromJson(Map<String, dynamic> jsonSerialization) {
    return AuthChallenge(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      deviceId: jsonSerialization['deviceId'] as String,
      challenge: _i1.ByteDataJsonExtension.fromJson(
        jsonSerialization['challenge'],
      ),
      expiresAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      isUsed: jsonSerialization['isUsed'] as bool,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = AuthChallengeTable();

  static const db = AuthChallengeRepository._();

  @override
  int? id;

  /// The vault attempting to authenticate
  String vaultId;

  /// The device attempting to authenticate
  String deviceId;

  /// Random challenge bytes (32 bytes)
  _i2.ByteData challenge;

  /// When the challenge expires (short-lived, e.g., 5 minutes)
  DateTime expiresAt;

  /// Whether the challenge has been used
  bool isUsed;

  /// When the challenge was created
  DateTime createdAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [AuthChallenge]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AuthChallenge copyWith({
    int? id,
    String? vaultId,
    String? deviceId,
    _i2.ByteData? challenge,
    DateTime? expiresAt,
    bool? isUsed,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AuthChallenge',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'deviceId': deviceId,
      'challenge': challenge.toJson(),
      'expiresAt': expiresAt.toJson(),
      'isUsed': isUsed,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AuthChallenge',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'deviceId': deviceId,
      'challenge': challenge.toJson(),
      'expiresAt': expiresAt.toJson(),
      'isUsed': isUsed,
      'createdAt': createdAt.toJson(),
    };
  }

  static AuthChallengeInclude include() {
    return AuthChallengeInclude._();
  }

  static AuthChallengeIncludeList includeList({
    _i1.WhereExpressionBuilder<AuthChallengeTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AuthChallengeTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AuthChallengeTable>? orderByList,
    AuthChallengeInclude? include,
  }) {
    return AuthChallengeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AuthChallenge.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(AuthChallenge.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AuthChallengeImpl extends AuthChallenge {
  _AuthChallengeImpl({
    int? id,
    required String vaultId,
    required String deviceId,
    required _i2.ByteData challenge,
    required DateTime expiresAt,
    bool? isUsed,
    required DateTime createdAt,
  }) : super._(
         id: id,
         vaultId: vaultId,
         deviceId: deviceId,
         challenge: challenge,
         expiresAt: expiresAt,
         isUsed: isUsed,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AuthChallenge]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AuthChallenge copyWith({
    Object? id = _Undefined,
    String? vaultId,
    String? deviceId,
    _i2.ByteData? challenge,
    DateTime? expiresAt,
    bool? isUsed,
    DateTime? createdAt,
  }) {
    return AuthChallenge(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      deviceId: deviceId ?? this.deviceId,
      challenge: challenge ?? this.challenge.clone(),
      expiresAt: expiresAt ?? this.expiresAt,
      isUsed: isUsed ?? this.isUsed,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class AuthChallengeUpdateTable extends _i1.UpdateTable<AuthChallengeTable> {
  AuthChallengeUpdateTable(super.table);

  _i1.ColumnValue<String, String> vaultId(String value) => _i1.ColumnValue(
    table.vaultId,
    value,
  );

  _i1.ColumnValue<String, String> deviceId(String value) => _i1.ColumnValue(
    table.deviceId,
    value,
  );

  _i1.ColumnValue<_i2.ByteData, _i2.ByteData> challenge(_i2.ByteData value) =>
      _i1.ColumnValue(
        table.challenge,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> expiresAt(DateTime value) =>
      _i1.ColumnValue(
        table.expiresAt,
        value,
      );

  _i1.ColumnValue<bool, bool> isUsed(bool value) => _i1.ColumnValue(
    table.isUsed,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );
}

class AuthChallengeTable extends _i1.Table<int?> {
  AuthChallengeTable({super.tableRelation})
    : super(tableName: 'auth_challenge') {
    updateTable = AuthChallengeUpdateTable(this);
    vaultId = _i1.ColumnString(
      'vaultId',
      this,
    );
    deviceId = _i1.ColumnString(
      'deviceId',
      this,
    );
    challenge = _i1.ColumnByteData(
      'challenge',
      this,
    );
    expiresAt = _i1.ColumnDateTime(
      'expiresAt',
      this,
    );
    isUsed = _i1.ColumnBool(
      'isUsed',
      this,
      hasDefault: true,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final AuthChallengeUpdateTable updateTable;

  /// The vault attempting to authenticate
  late final _i1.ColumnString vaultId;

  /// The device attempting to authenticate
  late final _i1.ColumnString deviceId;

  /// Random challenge bytes (32 bytes)
  late final _i1.ColumnByteData challenge;

  /// When the challenge expires (short-lived, e.g., 5 minutes)
  late final _i1.ColumnDateTime expiresAt;

  /// Whether the challenge has been used
  late final _i1.ColumnBool isUsed;

  /// When the challenge was created
  late final _i1.ColumnDateTime createdAt;

  @override
  List<_i1.Column> get columns => [
    id,
    vaultId,
    deviceId,
    challenge,
    expiresAt,
    isUsed,
    createdAt,
  ];
}

class AuthChallengeInclude extends _i1.IncludeObject {
  AuthChallengeInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => AuthChallenge.t;
}

class AuthChallengeIncludeList extends _i1.IncludeList {
  AuthChallengeIncludeList._({
    _i1.WhereExpressionBuilder<AuthChallengeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AuthChallenge.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => AuthChallenge.t;
}

class AuthChallengeRepository {
  const AuthChallengeRepository._();

  /// Returns a list of [AuthChallenge]s matching the given query parameters.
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
  Future<List<AuthChallenge>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<AuthChallengeTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AuthChallengeTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AuthChallengeTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<AuthChallenge>(
      where: where?.call(AuthChallenge.t),
      orderBy: orderBy?.call(AuthChallenge.t),
      orderByList: orderByList?.call(AuthChallenge.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [AuthChallenge] matching the given query parameters.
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
  Future<AuthChallenge?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<AuthChallengeTable>? where,
    int? offset,
    _i1.OrderByBuilder<AuthChallengeTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AuthChallengeTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<AuthChallenge>(
      where: where?.call(AuthChallenge.t),
      orderBy: orderBy?.call(AuthChallenge.t),
      orderByList: orderByList?.call(AuthChallenge.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [AuthChallenge] by its [id] or null if no such row exists.
  Future<AuthChallenge?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<AuthChallenge>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [AuthChallenge]s in the list and returns the inserted rows.
  ///
  /// The returned [AuthChallenge]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<AuthChallenge>> insert(
    _i1.Session session,
    List<AuthChallenge> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<AuthChallenge>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [AuthChallenge] and returns the inserted row.
  ///
  /// The returned [AuthChallenge] will have its `id` field set.
  Future<AuthChallenge> insertRow(
    _i1.Session session,
    AuthChallenge row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<AuthChallenge>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [AuthChallenge]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<AuthChallenge>> update(
    _i1.Session session,
    List<AuthChallenge> rows, {
    _i1.ColumnSelections<AuthChallengeTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<AuthChallenge>(
      rows,
      columns: columns?.call(AuthChallenge.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AuthChallenge]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AuthChallenge> updateRow(
    _i1.Session session,
    AuthChallenge row, {
    _i1.ColumnSelections<AuthChallengeTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<AuthChallenge>(
      row,
      columns: columns?.call(AuthChallenge.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AuthChallenge] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AuthChallenge?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<AuthChallengeUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<AuthChallenge>(
      id,
      columnValues: columnValues(AuthChallenge.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AuthChallenge]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<AuthChallenge>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<AuthChallengeUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<AuthChallengeTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AuthChallengeTable>? orderBy,
    _i1.OrderByListBuilder<AuthChallengeTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<AuthChallenge>(
      columnValues: columnValues(AuthChallenge.t.updateTable),
      where: where(AuthChallenge.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AuthChallenge.t),
      orderByList: orderByList?.call(AuthChallenge.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [AuthChallenge]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<AuthChallenge>> delete(
    _i1.Session session,
    List<AuthChallenge> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<AuthChallenge>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [AuthChallenge].
  Future<AuthChallenge> deleteRow(
    _i1.Session session,
    AuthChallenge row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AuthChallenge>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<AuthChallenge>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<AuthChallengeTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<AuthChallenge>(
      where: where(AuthChallenge.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<AuthChallengeTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<AuthChallenge>(
      where: where?.call(AuthChallenge.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
