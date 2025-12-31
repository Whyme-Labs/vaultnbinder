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

/// Tracks vault usage, limits, and subscription status.
/// Separate from Vault to keep auth data and billing data decoupled.
abstract class VaultAccount
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  VaultAccount._({
    this.id,
    required this.vaultId,
    String? tier,
    int? storageUsedBytes,
    int? blobCount,
    int? deviceCount,
    int? maxStorageBytes,
    int? maxDevices,
    int? maxBlobsPerDay,
    this.billingEmail,
    this.stripeCustomerId,
    this.stripeSubscriptionId,
    this.subscriptionExpiresAt,
    required this.createdAt,
    required this.lastActiveAt,
  }) : tier = tier ?? 'free',
       storageUsedBytes = storageUsedBytes ?? 0,
       blobCount = blobCount ?? 0,
       deviceCount = deviceCount ?? 0,
       maxStorageBytes = maxStorageBytes ?? 104857600,
       maxDevices = maxDevices ?? 2,
       maxBlobsPerDay = maxBlobsPerDay ?? 100;

  factory VaultAccount({
    int? id,
    required String vaultId,
    String? tier,
    int? storageUsedBytes,
    int? blobCount,
    int? deviceCount,
    int? maxStorageBytes,
    int? maxDevices,
    int? maxBlobsPerDay,
    String? billingEmail,
    String? stripeCustomerId,
    String? stripeSubscriptionId,
    DateTime? subscriptionExpiresAt,
    required DateTime createdAt,
    required DateTime lastActiveAt,
  }) = _VaultAccountImpl;

  factory VaultAccount.fromJson(Map<String, dynamic> jsonSerialization) {
    return VaultAccount(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      tier: jsonSerialization['tier'] as String,
      storageUsedBytes: jsonSerialization['storageUsedBytes'] as int,
      blobCount: jsonSerialization['blobCount'] as int,
      deviceCount: jsonSerialization['deviceCount'] as int,
      maxStorageBytes: jsonSerialization['maxStorageBytes'] as int,
      maxDevices: jsonSerialization['maxDevices'] as int,
      maxBlobsPerDay: jsonSerialization['maxBlobsPerDay'] as int,
      billingEmail: jsonSerialization['billingEmail'] as String?,
      stripeCustomerId: jsonSerialization['stripeCustomerId'] as String?,
      stripeSubscriptionId:
          jsonSerialization['stripeSubscriptionId'] as String?,
      subscriptionExpiresAt: jsonSerialization['subscriptionExpiresAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['subscriptionExpiresAt'],
            ),
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      lastActiveAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastActiveAt'],
      ),
    );
  }

  static final t = VaultAccountTable();

  static const db = VaultAccountRepository._();

  @override
  int? id;

  /// Reference to the vault
  String vaultId;

  /// Subscription tier (free, pro, team)
  String tier;

  /// Current storage used in bytes
  int storageUsedBytes;

  /// Number of encrypted blobs stored
  int blobCount;

  /// Number of registered devices
  int deviceCount;

  /// Maximum storage allowed (based on tier)
  int maxStorageBytes;

  /// Maximum devices allowed (based on tier)
  int maxDevices;

  /// Maximum blobs allowed per day (rate limit)
  int maxBlobsPerDay;

  /// Billing email (optional, for receipts)
  String? billingEmail;

  /// Stripe customer ID (optional)
  String? stripeCustomerId;

  /// Stripe subscription ID (optional)
  String? stripeSubscriptionId;

  /// When subscription expires (null = no expiry for free tier)
  DateTime? subscriptionExpiresAt;

  /// When the account was created
  DateTime createdAt;

  /// Last activity timestamp
  DateTime lastActiveAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [VaultAccount]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  VaultAccount copyWith({
    int? id,
    String? vaultId,
    String? tier,
    int? storageUsedBytes,
    int? blobCount,
    int? deviceCount,
    int? maxStorageBytes,
    int? maxDevices,
    int? maxBlobsPerDay,
    String? billingEmail,
    String? stripeCustomerId,
    String? stripeSubscriptionId,
    DateTime? subscriptionExpiresAt,
    DateTime? createdAt,
    DateTime? lastActiveAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VaultAccount',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'tier': tier,
      'storageUsedBytes': storageUsedBytes,
      'blobCount': blobCount,
      'deviceCount': deviceCount,
      'maxStorageBytes': maxStorageBytes,
      'maxDevices': maxDevices,
      'maxBlobsPerDay': maxBlobsPerDay,
      if (billingEmail != null) 'billingEmail': billingEmail,
      if (stripeCustomerId != null) 'stripeCustomerId': stripeCustomerId,
      if (stripeSubscriptionId != null)
        'stripeSubscriptionId': stripeSubscriptionId,
      if (subscriptionExpiresAt != null)
        'subscriptionExpiresAt': subscriptionExpiresAt?.toJson(),
      'createdAt': createdAt.toJson(),
      'lastActiveAt': lastActiveAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VaultAccount',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'tier': tier,
      'storageUsedBytes': storageUsedBytes,
      'blobCount': blobCount,
      'deviceCount': deviceCount,
      'maxStorageBytes': maxStorageBytes,
      'maxDevices': maxDevices,
      'maxBlobsPerDay': maxBlobsPerDay,
      if (billingEmail != null) 'billingEmail': billingEmail,
      if (stripeCustomerId != null) 'stripeCustomerId': stripeCustomerId,
      if (stripeSubscriptionId != null)
        'stripeSubscriptionId': stripeSubscriptionId,
      if (subscriptionExpiresAt != null)
        'subscriptionExpiresAt': subscriptionExpiresAt?.toJson(),
      'createdAt': createdAt.toJson(),
      'lastActiveAt': lastActiveAt.toJson(),
    };
  }

  static VaultAccountInclude include() {
    return VaultAccountInclude._();
  }

  static VaultAccountIncludeList includeList({
    _i1.WhereExpressionBuilder<VaultAccountTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<VaultAccountTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<VaultAccountTable>? orderByList,
    VaultAccountInclude? include,
  }) {
    return VaultAccountIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(VaultAccount.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(VaultAccount.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VaultAccountImpl extends VaultAccount {
  _VaultAccountImpl({
    int? id,
    required String vaultId,
    String? tier,
    int? storageUsedBytes,
    int? blobCount,
    int? deviceCount,
    int? maxStorageBytes,
    int? maxDevices,
    int? maxBlobsPerDay,
    String? billingEmail,
    String? stripeCustomerId,
    String? stripeSubscriptionId,
    DateTime? subscriptionExpiresAt,
    required DateTime createdAt,
    required DateTime lastActiveAt,
  }) : super._(
         id: id,
         vaultId: vaultId,
         tier: tier,
         storageUsedBytes: storageUsedBytes,
         blobCount: blobCount,
         deviceCount: deviceCount,
         maxStorageBytes: maxStorageBytes,
         maxDevices: maxDevices,
         maxBlobsPerDay: maxBlobsPerDay,
         billingEmail: billingEmail,
         stripeCustomerId: stripeCustomerId,
         stripeSubscriptionId: stripeSubscriptionId,
         subscriptionExpiresAt: subscriptionExpiresAt,
         createdAt: createdAt,
         lastActiveAt: lastActiveAt,
       );

  /// Returns a shallow copy of this [VaultAccount]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  VaultAccount copyWith({
    Object? id = _Undefined,
    String? vaultId,
    String? tier,
    int? storageUsedBytes,
    int? blobCount,
    int? deviceCount,
    int? maxStorageBytes,
    int? maxDevices,
    int? maxBlobsPerDay,
    Object? billingEmail = _Undefined,
    Object? stripeCustomerId = _Undefined,
    Object? stripeSubscriptionId = _Undefined,
    Object? subscriptionExpiresAt = _Undefined,
    DateTime? createdAt,
    DateTime? lastActiveAt,
  }) {
    return VaultAccount(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      tier: tier ?? this.tier,
      storageUsedBytes: storageUsedBytes ?? this.storageUsedBytes,
      blobCount: blobCount ?? this.blobCount,
      deviceCount: deviceCount ?? this.deviceCount,
      maxStorageBytes: maxStorageBytes ?? this.maxStorageBytes,
      maxDevices: maxDevices ?? this.maxDevices,
      maxBlobsPerDay: maxBlobsPerDay ?? this.maxBlobsPerDay,
      billingEmail: billingEmail is String? ? billingEmail : this.billingEmail,
      stripeCustomerId: stripeCustomerId is String?
          ? stripeCustomerId
          : this.stripeCustomerId,
      stripeSubscriptionId: stripeSubscriptionId is String?
          ? stripeSubscriptionId
          : this.stripeSubscriptionId,
      subscriptionExpiresAt: subscriptionExpiresAt is DateTime?
          ? subscriptionExpiresAt
          : this.subscriptionExpiresAt,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }
}

class VaultAccountUpdateTable extends _i1.UpdateTable<VaultAccountTable> {
  VaultAccountUpdateTable(super.table);

  _i1.ColumnValue<String, String> vaultId(String value) => _i1.ColumnValue(
    table.vaultId,
    value,
  );

  _i1.ColumnValue<String, String> tier(String value) => _i1.ColumnValue(
    table.tier,
    value,
  );

  _i1.ColumnValue<int, int> storageUsedBytes(int value) => _i1.ColumnValue(
    table.storageUsedBytes,
    value,
  );

  _i1.ColumnValue<int, int> blobCount(int value) => _i1.ColumnValue(
    table.blobCount,
    value,
  );

  _i1.ColumnValue<int, int> deviceCount(int value) => _i1.ColumnValue(
    table.deviceCount,
    value,
  );

  _i1.ColumnValue<int, int> maxStorageBytes(int value) => _i1.ColumnValue(
    table.maxStorageBytes,
    value,
  );

  _i1.ColumnValue<int, int> maxDevices(int value) => _i1.ColumnValue(
    table.maxDevices,
    value,
  );

  _i1.ColumnValue<int, int> maxBlobsPerDay(int value) => _i1.ColumnValue(
    table.maxBlobsPerDay,
    value,
  );

  _i1.ColumnValue<String, String> billingEmail(String? value) =>
      _i1.ColumnValue(
        table.billingEmail,
        value,
      );

  _i1.ColumnValue<String, String> stripeCustomerId(String? value) =>
      _i1.ColumnValue(
        table.stripeCustomerId,
        value,
      );

  _i1.ColumnValue<String, String> stripeSubscriptionId(String? value) =>
      _i1.ColumnValue(
        table.stripeSubscriptionId,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> subscriptionExpiresAt(DateTime? value) =>
      _i1.ColumnValue(
        table.subscriptionExpiresAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> lastActiveAt(DateTime value) =>
      _i1.ColumnValue(
        table.lastActiveAt,
        value,
      );
}

class VaultAccountTable extends _i1.Table<int?> {
  VaultAccountTable({super.tableRelation}) : super(tableName: 'vault_account') {
    updateTable = VaultAccountUpdateTable(this);
    vaultId = _i1.ColumnString(
      'vaultId',
      this,
    );
    tier = _i1.ColumnString(
      'tier',
      this,
      hasDefault: true,
    );
    storageUsedBytes = _i1.ColumnInt(
      'storageUsedBytes',
      this,
      hasDefault: true,
    );
    blobCount = _i1.ColumnInt(
      'blobCount',
      this,
      hasDefault: true,
    );
    deviceCount = _i1.ColumnInt(
      'deviceCount',
      this,
      hasDefault: true,
    );
    maxStorageBytes = _i1.ColumnInt(
      'maxStorageBytes',
      this,
      hasDefault: true,
    );
    maxDevices = _i1.ColumnInt(
      'maxDevices',
      this,
      hasDefault: true,
    );
    maxBlobsPerDay = _i1.ColumnInt(
      'maxBlobsPerDay',
      this,
      hasDefault: true,
    );
    billingEmail = _i1.ColumnString(
      'billingEmail',
      this,
    );
    stripeCustomerId = _i1.ColumnString(
      'stripeCustomerId',
      this,
    );
    stripeSubscriptionId = _i1.ColumnString(
      'stripeSubscriptionId',
      this,
    );
    subscriptionExpiresAt = _i1.ColumnDateTime(
      'subscriptionExpiresAt',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
    lastActiveAt = _i1.ColumnDateTime(
      'lastActiveAt',
      this,
    );
  }

  late final VaultAccountUpdateTable updateTable;

  /// Reference to the vault
  late final _i1.ColumnString vaultId;

  /// Subscription tier (free, pro, team)
  late final _i1.ColumnString tier;

  /// Current storage used in bytes
  late final _i1.ColumnInt storageUsedBytes;

  /// Number of encrypted blobs stored
  late final _i1.ColumnInt blobCount;

  /// Number of registered devices
  late final _i1.ColumnInt deviceCount;

  /// Maximum storage allowed (based on tier)
  late final _i1.ColumnInt maxStorageBytes;

  /// Maximum devices allowed (based on tier)
  late final _i1.ColumnInt maxDevices;

  /// Maximum blobs allowed per day (rate limit)
  late final _i1.ColumnInt maxBlobsPerDay;

  /// Billing email (optional, for receipts)
  late final _i1.ColumnString billingEmail;

  /// Stripe customer ID (optional)
  late final _i1.ColumnString stripeCustomerId;

  /// Stripe subscription ID (optional)
  late final _i1.ColumnString stripeSubscriptionId;

  /// When subscription expires (null = no expiry for free tier)
  late final _i1.ColumnDateTime subscriptionExpiresAt;

  /// When the account was created
  late final _i1.ColumnDateTime createdAt;

  /// Last activity timestamp
  late final _i1.ColumnDateTime lastActiveAt;

  @override
  List<_i1.Column> get columns => [
    id,
    vaultId,
    tier,
    storageUsedBytes,
    blobCount,
    deviceCount,
    maxStorageBytes,
    maxDevices,
    maxBlobsPerDay,
    billingEmail,
    stripeCustomerId,
    stripeSubscriptionId,
    subscriptionExpiresAt,
    createdAt,
    lastActiveAt,
  ];
}

class VaultAccountInclude extends _i1.IncludeObject {
  VaultAccountInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => VaultAccount.t;
}

class VaultAccountIncludeList extends _i1.IncludeList {
  VaultAccountIncludeList._({
    _i1.WhereExpressionBuilder<VaultAccountTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(VaultAccount.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => VaultAccount.t;
}

class VaultAccountRepository {
  const VaultAccountRepository._();

  /// Returns a list of [VaultAccount]s matching the given query parameters.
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
  Future<List<VaultAccount>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<VaultAccountTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<VaultAccountTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<VaultAccountTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<VaultAccount>(
      where: where?.call(VaultAccount.t),
      orderBy: orderBy?.call(VaultAccount.t),
      orderByList: orderByList?.call(VaultAccount.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [VaultAccount] matching the given query parameters.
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
  Future<VaultAccount?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<VaultAccountTable>? where,
    int? offset,
    _i1.OrderByBuilder<VaultAccountTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<VaultAccountTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<VaultAccount>(
      where: where?.call(VaultAccount.t),
      orderBy: orderBy?.call(VaultAccount.t),
      orderByList: orderByList?.call(VaultAccount.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [VaultAccount] by its [id] or null if no such row exists.
  Future<VaultAccount?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<VaultAccount>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [VaultAccount]s in the list and returns the inserted rows.
  ///
  /// The returned [VaultAccount]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<VaultAccount>> insert(
    _i1.Session session,
    List<VaultAccount> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<VaultAccount>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [VaultAccount] and returns the inserted row.
  ///
  /// The returned [VaultAccount] will have its `id` field set.
  Future<VaultAccount> insertRow(
    _i1.Session session,
    VaultAccount row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<VaultAccount>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [VaultAccount]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<VaultAccount>> update(
    _i1.Session session,
    List<VaultAccount> rows, {
    _i1.ColumnSelections<VaultAccountTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<VaultAccount>(
      rows,
      columns: columns?.call(VaultAccount.t),
      transaction: transaction,
    );
  }

  /// Updates a single [VaultAccount]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<VaultAccount> updateRow(
    _i1.Session session,
    VaultAccount row, {
    _i1.ColumnSelections<VaultAccountTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<VaultAccount>(
      row,
      columns: columns?.call(VaultAccount.t),
      transaction: transaction,
    );
  }

  /// Updates a single [VaultAccount] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<VaultAccount?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<VaultAccountUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<VaultAccount>(
      id,
      columnValues: columnValues(VaultAccount.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [VaultAccount]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<VaultAccount>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<VaultAccountUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<VaultAccountTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<VaultAccountTable>? orderBy,
    _i1.OrderByListBuilder<VaultAccountTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<VaultAccount>(
      columnValues: columnValues(VaultAccount.t.updateTable),
      where: where(VaultAccount.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(VaultAccount.t),
      orderByList: orderByList?.call(VaultAccount.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [VaultAccount]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<VaultAccount>> delete(
    _i1.Session session,
    List<VaultAccount> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<VaultAccount>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [VaultAccount].
  Future<VaultAccount> deleteRow(
    _i1.Session session,
    VaultAccount row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<VaultAccount>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<VaultAccount>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<VaultAccountTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<VaultAccount>(
      where: where(VaultAccount.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<VaultAccountTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<VaultAccount>(
      where: where?.call(VaultAccount.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
