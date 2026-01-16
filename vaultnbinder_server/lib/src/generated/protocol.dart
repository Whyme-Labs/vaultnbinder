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
import 'package:serverpod/protocol.dart' as _i2;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _i3;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _i4;
import 'auth_challenge.dart' as _i5;
import 'auth_exception.dart' as _i6;
import 'auth_response.dart' as _i7;
import 'auth_token.dart' as _i8;
import 'cipher_blob.dart' as _i9;
import 'cloud_backup.dart' as _i10;
import 'device.dart' as _i11;
import 'device_platform.dart' as _i12;
import 'greetings/greeting.dart' as _i13;
import 'model_download_info.dart' as _i14;
import 'object_type.dart' as _i15;
import 'sync_checkpoint.dart' as _i16;
import 'sync_exception.dart' as _i17;
import 'sync_request.dart' as _i18;
import 'sync_response.dart' as _i19;
import 'sync_result.dart' as _i20;
import 'token_info.dart' as _i21;
import 'usage_limit_exception.dart' as _i22;
import 'vault.dart' as _i23;
import 'vault_account.dart' as _i24;
import 'package:vaultnbinder_server_server/src/generated/cloud_backup.dart'
    as _i25;
import 'package:vaultnbinder_server_server/src/generated/device.dart' as _i26;
import 'package:vaultnbinder_server_server/src/generated/cipher_blob.dart'
    as _i27;
export 'auth_challenge.dart';
export 'auth_exception.dart';
export 'auth_response.dart';
export 'auth_token.dart';
export 'cipher_blob.dart';
export 'cloud_backup.dart';
export 'device.dart';
export 'device_platform.dart';
export 'greetings/greeting.dart';
export 'model_download_info.dart';
export 'object_type.dart';
export 'sync_checkpoint.dart';
export 'sync_exception.dart';
export 'sync_request.dart';
export 'sync_response.dart';
export 'sync_result.dart';
export 'token_info.dart';
export 'usage_limit_exception.dart';
export 'vault.dart';
export 'vault_account.dart';

class Protocol extends _i1.SerializationManagerServer {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static final List<_i2.TableDefinition> targetTableDefinitions = [
    _i2.TableDefinition(
      name: 'auth_challenge',
      dartName: 'AuthChallenge',
      schema: 'public',
      module: 'vaultnbinder_server',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'auth_challenge_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'vaultId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'deviceId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'challenge',
          columnType: _i2.ColumnType.bytea,
          isNullable: false,
          dartType: 'dart:typed_data:ByteData',
        ),
        _i2.ColumnDefinition(
          name: 'expiresAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'isUsed',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'auth_challenge_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'auth_challenge_vault_device_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'vaultId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'deviceId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'auth_challenge_expires_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'expiresAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'auth_token',
      dartName: 'AuthToken',
      schema: 'public',
      module: 'vaultnbinder_server',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'auth_token_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'vaultId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'deviceId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'tokenHash',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'expiresAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'isRevoked',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _i2.ColumnDefinition(
          name: 'issuedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'auth_token_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'auth_token_vault_device_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'vaultId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'deviceId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'auth_token_hash_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'tokenHash',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'auth_token_expires_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'expiresAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'cipher_blob',
      dartName: 'CipherBlob',
      schema: 'public',
      module: 'vaultnbinder_server',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'cipher_blob_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'vaultId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'objectId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'objectType',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'ciphertext',
          columnType: _i2.ColumnType.bytea,
          isNullable: false,
          dartType: 'dart:typed_data:ByteData',
        ),
        _i2.ColumnDefinition(
          name: 'encryptedDek',
          columnType: _i2.ColumnType.bytea,
          isNullable: false,
          dartType: 'dart:typed_data:ByteData',
        ),
        _i2.ColumnDefinition(
          name: 'version',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'lastModified',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'lastModifiedBy',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'isDeleted',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'cipher_blob_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'cipher_blob_vault_object_unique_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'vaultId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'objectId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'cipher_blob_vault_modified_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'vaultId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'lastModified',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'cipher_blob_vault_type_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'vaultId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'objectType',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'cloud_backup',
      dartName: 'CloudBackup',
      schema: 'public',
      module: 'vaultnbinder_server',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'cloud_backup_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'vaultId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'backupId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'createdByDevice',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'sizeBytes',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'encryptedData',
          columnType: _i2.ColumnType.bytea,
          isNullable: false,
          dartType: 'dart:typed_data:ByteData',
        ),
        _i2.ColumnDefinition(
          name: 'formatVersion',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _i2.ColumnDefinition(
          name: 'label',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'cloud_backup_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'cloud_backup_vault_backup_unique_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'vaultId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'backupId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'cloud_backup_vault_created_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'vaultId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'device',
      dartName: 'Device',
      schema: 'public',
      module: 'vaultnbinder_server',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'device_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'vaultId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'deviceId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'deviceName',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'platform',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'registeredAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'lastSyncAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'pushToken',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'isAuthorized',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'device_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'device_vault_device_unique_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'vaultId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'deviceId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'device_vault_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'vaultId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'sync_checkpoint',
      dartName: 'SyncCheckpoint',
      schema: 'public',
      module: 'vaultnbinder_server',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'sync_checkpoint_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'vaultId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'deviceId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'lastSyncAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'vectorClock',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'lastSyncCount',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'sync_checkpoint_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'sync_checkpoint_vault_device_unique_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'vaultId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'deviceId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'vault',
      dartName: 'Vault',
      schema: 'public',
      module: 'vaultnbinder_server',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'vault_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'vaultId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'publicKey',
          columnType: _i2.ColumnType.bytea,
          isNullable: true,
          dartType: 'dart:typed_data:ByteData?',
        ),
        _i2.ColumnDefinition(
          name: 'email',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'keySalt',
          columnType: _i2.ColumnType.bytea,
          isNullable: false,
          dartType: 'dart:typed_data:ByteData',
        ),
        _i2.ColumnDefinition(
          name: 'keyVerification',
          columnType: _i2.ColumnType.bytea,
          isNullable: false,
          dartType: 'dart:typed_data:ByteData',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'lastAccessedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'isActive',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'vault_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'vault_id_unique_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'vaultId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'vault_email_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'email',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'vault_account',
      dartName: 'VaultAccount',
      schema: 'public',
      module: 'vaultnbinder_server',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'vault_account_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'vaultId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'tier',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'free\'::text',
        ),
        _i2.ColumnDefinition(
          name: 'storageUsedBytes',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _i2.ColumnDefinition(
          name: 'blobCount',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _i2.ColumnDefinition(
          name: 'deviceCount',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _i2.ColumnDefinition(
          name: 'maxStorageBytes',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '104857600',
        ),
        _i2.ColumnDefinition(
          name: 'maxDevices',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '2',
        ),
        _i2.ColumnDefinition(
          name: 'maxBlobsPerDay',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '100',
        ),
        _i2.ColumnDefinition(
          name: 'billingEmail',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'stripeCustomerId',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'stripeSubscriptionId',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'subscriptionExpiresAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'lastActiveAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'vault_account_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'vault_account_vault_id_unique_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'vaultId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'vault_account_tier_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'tier',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'vault_account_stripe_customer_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'stripeCustomerId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    ..._i3.Protocol.targetTableDefinitions,
    ..._i4.Protocol.targetTableDefinitions,
    ..._i2.Protocol.targetTableDefinitions,
  ];

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i5.AuthChallenge) {
      return _i5.AuthChallenge.fromJson(data) as T;
    }
    if (t == _i6.AuthException) {
      return _i6.AuthException.fromJson(data) as T;
    }
    if (t == _i7.AuthResponse) {
      return _i7.AuthResponse.fromJson(data) as T;
    }
    if (t == _i8.AuthToken) {
      return _i8.AuthToken.fromJson(data) as T;
    }
    if (t == _i9.CipherBlob) {
      return _i9.CipherBlob.fromJson(data) as T;
    }
    if (t == _i10.CloudBackup) {
      return _i10.CloudBackup.fromJson(data) as T;
    }
    if (t == _i11.Device) {
      return _i11.Device.fromJson(data) as T;
    }
    if (t == _i12.DevicePlatform) {
      return _i12.DevicePlatform.fromJson(data) as T;
    }
    if (t == _i13.Greeting) {
      return _i13.Greeting.fromJson(data) as T;
    }
    if (t == _i14.ModelDownloadInfo) {
      return _i14.ModelDownloadInfo.fromJson(data) as T;
    }
    if (t == _i15.ObjectType) {
      return _i15.ObjectType.fromJson(data) as T;
    }
    if (t == _i16.SyncCheckpoint) {
      return _i16.SyncCheckpoint.fromJson(data) as T;
    }
    if (t == _i17.SyncException) {
      return _i17.SyncException.fromJson(data) as T;
    }
    if (t == _i18.SyncRequest) {
      return _i18.SyncRequest.fromJson(data) as T;
    }
    if (t == _i19.SyncResponse) {
      return _i19.SyncResponse.fromJson(data) as T;
    }
    if (t == _i20.SyncResult) {
      return _i20.SyncResult.fromJson(data) as T;
    }
    if (t == _i21.TokenInfo) {
      return _i21.TokenInfo.fromJson(data) as T;
    }
    if (t == _i22.UsageLimitException) {
      return _i22.UsageLimitException.fromJson(data) as T;
    }
    if (t == _i23.Vault) {
      return _i23.Vault.fromJson(data) as T;
    }
    if (t == _i24.VaultAccount) {
      return _i24.VaultAccount.fromJson(data) as T;
    }
    if (t == _i1.getType<_i5.AuthChallenge?>()) {
      return (data != null ? _i5.AuthChallenge.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.AuthException?>()) {
      return (data != null ? _i6.AuthException.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.AuthResponse?>()) {
      return (data != null ? _i7.AuthResponse.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.AuthToken?>()) {
      return (data != null ? _i8.AuthToken.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.CipherBlob?>()) {
      return (data != null ? _i9.CipherBlob.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.CloudBackup?>()) {
      return (data != null ? _i10.CloudBackup.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.Device?>()) {
      return (data != null ? _i11.Device.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.DevicePlatform?>()) {
      return (data != null ? _i12.DevicePlatform.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.Greeting?>()) {
      return (data != null ? _i13.Greeting.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.ModelDownloadInfo?>()) {
      return (data != null ? _i14.ModelDownloadInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.ObjectType?>()) {
      return (data != null ? _i15.ObjectType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.SyncCheckpoint?>()) {
      return (data != null ? _i16.SyncCheckpoint.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i17.SyncException?>()) {
      return (data != null ? _i17.SyncException.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i18.SyncRequest?>()) {
      return (data != null ? _i18.SyncRequest.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i19.SyncResponse?>()) {
      return (data != null ? _i19.SyncResponse.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.SyncResult?>()) {
      return (data != null ? _i20.SyncResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i21.TokenInfo?>()) {
      return (data != null ? _i21.TokenInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.UsageLimitException?>()) {
      return (data != null ? _i22.UsageLimitException.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i23.Vault?>()) {
      return (data != null ? _i23.Vault.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i24.VaultAccount?>()) {
      return (data != null ? _i24.VaultAccount.fromJson(data) : null) as T;
    }
    if (t == List<_i9.CipherBlob>) {
      return (data as List).map((e) => deserialize<_i9.CipherBlob>(e)).toList()
          as T;
    }
    if (t == _i1.getType<List<_i9.CipherBlob>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i9.CipherBlob>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _i1.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i25.CloudBackup>) {
      return (data as List)
              .map((e) => deserialize<_i25.CloudBackup>(e))
              .toList()
          as T;
    }
    if (t == Map<String, dynamic>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<dynamic>(v)),
          )
          as T;
    }
    if (t == List<_i26.Device>) {
      return (data as List).map((e) => deserialize<_i26.Device>(e)).toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _i1.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i27.CipherBlob>) {
      return (data as List).map((e) => deserialize<_i27.CipherBlob>(e)).toList()
          as T;
    }
    try {
      return _i3.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i4.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i2.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i5.AuthChallenge => 'AuthChallenge',
      _i6.AuthException => 'AuthException',
      _i7.AuthResponse => 'AuthResponse',
      _i8.AuthToken => 'AuthToken',
      _i9.CipherBlob => 'CipherBlob',
      _i10.CloudBackup => 'CloudBackup',
      _i11.Device => 'Device',
      _i12.DevicePlatform => 'DevicePlatform',
      _i13.Greeting => 'Greeting',
      _i14.ModelDownloadInfo => 'ModelDownloadInfo',
      _i15.ObjectType => 'ObjectType',
      _i16.SyncCheckpoint => 'SyncCheckpoint',
      _i17.SyncException => 'SyncException',
      _i18.SyncRequest => 'SyncRequest',
      _i19.SyncResponse => 'SyncResponse',
      _i20.SyncResult => 'SyncResult',
      _i21.TokenInfo => 'TokenInfo',
      _i22.UsageLimitException => 'UsageLimitException',
      _i23.Vault => 'Vault',
      _i24.VaultAccount => 'VaultAccount',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'vaultnbinder_server.',
        '',
      );
    }

    switch (data) {
      case _i5.AuthChallenge():
        return 'AuthChallenge';
      case _i6.AuthException():
        return 'AuthException';
      case _i7.AuthResponse():
        return 'AuthResponse';
      case _i8.AuthToken():
        return 'AuthToken';
      case _i9.CipherBlob():
        return 'CipherBlob';
      case _i10.CloudBackup():
        return 'CloudBackup';
      case _i11.Device():
        return 'Device';
      case _i12.DevicePlatform():
        return 'DevicePlatform';
      case _i13.Greeting():
        return 'Greeting';
      case _i14.ModelDownloadInfo():
        return 'ModelDownloadInfo';
      case _i15.ObjectType():
        return 'ObjectType';
      case _i16.SyncCheckpoint():
        return 'SyncCheckpoint';
      case _i17.SyncException():
        return 'SyncException';
      case _i18.SyncRequest():
        return 'SyncRequest';
      case _i19.SyncResponse():
        return 'SyncResponse';
      case _i20.SyncResult():
        return 'SyncResult';
      case _i21.TokenInfo():
        return 'TokenInfo';
      case _i22.UsageLimitException():
        return 'UsageLimitException';
      case _i23.Vault():
        return 'Vault';
      case _i24.VaultAccount():
        return 'VaultAccount';
    }
    className = _i2.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod.$className';
    }
    className = _i3.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i4.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AuthChallenge') {
      return deserialize<_i5.AuthChallenge>(data['data']);
    }
    if (dataClassName == 'AuthException') {
      return deserialize<_i6.AuthException>(data['data']);
    }
    if (dataClassName == 'AuthResponse') {
      return deserialize<_i7.AuthResponse>(data['data']);
    }
    if (dataClassName == 'AuthToken') {
      return deserialize<_i8.AuthToken>(data['data']);
    }
    if (dataClassName == 'CipherBlob') {
      return deserialize<_i9.CipherBlob>(data['data']);
    }
    if (dataClassName == 'CloudBackup') {
      return deserialize<_i10.CloudBackup>(data['data']);
    }
    if (dataClassName == 'Device') {
      return deserialize<_i11.Device>(data['data']);
    }
    if (dataClassName == 'DevicePlatform') {
      return deserialize<_i12.DevicePlatform>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_i13.Greeting>(data['data']);
    }
    if (dataClassName == 'ModelDownloadInfo') {
      return deserialize<_i14.ModelDownloadInfo>(data['data']);
    }
    if (dataClassName == 'ObjectType') {
      return deserialize<_i15.ObjectType>(data['data']);
    }
    if (dataClassName == 'SyncCheckpoint') {
      return deserialize<_i16.SyncCheckpoint>(data['data']);
    }
    if (dataClassName == 'SyncException') {
      return deserialize<_i17.SyncException>(data['data']);
    }
    if (dataClassName == 'SyncRequest') {
      return deserialize<_i18.SyncRequest>(data['data']);
    }
    if (dataClassName == 'SyncResponse') {
      return deserialize<_i19.SyncResponse>(data['data']);
    }
    if (dataClassName == 'SyncResult') {
      return deserialize<_i20.SyncResult>(data['data']);
    }
    if (dataClassName == 'TokenInfo') {
      return deserialize<_i21.TokenInfo>(data['data']);
    }
    if (dataClassName == 'UsageLimitException') {
      return deserialize<_i22.UsageLimitException>(data['data']);
    }
    if (dataClassName == 'Vault') {
      return deserialize<_i23.Vault>(data['data']);
    }
    if (dataClassName == 'VaultAccount') {
      return deserialize<_i24.VaultAccount>(data['data']);
    }
    if (dataClassName.startsWith('serverpod.')) {
      data['className'] = dataClassName.substring(10);
      return _i2.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i3.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i4.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  @override
  _i1.Table? getTableForType(Type t) {
    {
      var table = _i3.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _i4.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _i2.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _i5.AuthChallenge:
        return _i5.AuthChallenge.t;
      case _i8.AuthToken:
        return _i8.AuthToken.t;
      case _i9.CipherBlob:
        return _i9.CipherBlob.t;
      case _i10.CloudBackup:
        return _i10.CloudBackup.t;
      case _i11.Device:
        return _i11.Device.t;
      case _i16.SyncCheckpoint:
        return _i16.SyncCheckpoint.t;
      case _i23.Vault:
        return _i23.Vault.t;
      case _i24.VaultAccount:
        return _i24.VaultAccount.t;
    }
    return null;
  }

  @override
  List<_i2.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  String getModuleName() => 'vaultnbinder_server';
}
