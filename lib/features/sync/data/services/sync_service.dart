import 'dart:async';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:vaultnbinder_client/vaultnbinder_server_client.dart';

import '../../../../encryption/data/services/crypto_service.dart';
import '../../domain/entities/sync_entities.dart';

/// Service for syncing data with the Serverpod backend.
///
/// Implements zero-knowledge sync - all data is encrypted locally
/// before being sent to the server.
class SyncService {
  final CryptoService _cryptoService;
  final String _serverUrl;

  Client? _client;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  bool _isConnected = false;
  DateTime? _lastSyncAt;

  SyncService({required CryptoService cryptoService, required String serverUrl})
    : _cryptoService = cryptoService,
      _serverUrl = serverUrl;

  /// Whether the client is connected to the server.
  bool get isConnected => _isConnected;

  /// Last successful sync timestamp.
  DateTime? get lastSyncAt => _lastSyncAt;

  /// Initialize the sync service and connect to the server.
  Future<void> initialize() async {
    _client = Client(_serverUrl)
      ..connectivityMonitor = FlutterConnectivityMonitor();

    // Listen for connectivity changes
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      _handleConnectivityChange,
    );

    // Check initial connectivity
    final result = await Connectivity().checkConnectivity();
    _isConnected = !result.contains(ConnectivityResult.none);
  }

  /// Dispose resources.
  void dispose() {
    _connectivitySubscription?.cancel();
    _client?.close();
  }

  void _handleConnectivityChange(List<ConnectivityResult> result) {
    _isConnected = !result.contains(ConnectivityResult.none);
  }

  // ============================================================
  // VAULT OPERATIONS
  // ============================================================

  /// Create a new vault on the server.
  Future<Vault> createVault({
    required String vaultId,
    required Uint8List keySalt,
    required Uint8List keyVerification,
    required Uint8List publicKey,
    String? email,
  }) async {
    _ensureConnected();

    return await _client!.vault.createVault(
      vaultId: vaultId,
      keySalt: ByteData.sublistView(keySalt),
      keyVerification: ByteData.sublistView(keyVerification),
      publicKey: ByteData.sublistView(publicKey),
      email: email,
    );
  }

  /// Get vault metadata from server.
  Future<Vault?> getVault(String vaultId) async {
    _ensureConnected();
    return await _client!.vault.getVault(vaultId: vaultId);
  }

  /// Check if vault exists on server.
  Future<bool> vaultExists(String vaultId) async {
    _ensureConnected();
    return await _client!.vault.vaultExists(vaultId: vaultId);
  }

  // ============================================================
  // DEVICE OPERATIONS
  // ============================================================

  /// Register this device with the vault.
  Future<Device> registerDevice({
    required String vaultId,
    required SyncDeviceInfo deviceInfo,
  }) async {
    _ensureConnected();

    return await _client!.device.registerDevice(
      vaultId: vaultId,
      deviceId: deviceInfo.deviceId,
      deviceName: deviceInfo.deviceName,
      platform: deviceInfo.platform,
      pushToken: deviceInfo.pushToken,
    );
  }

  /// Check if this device is authorized.
  Future<bool> isDeviceAuthorized({
    required String vaultId,
    required String deviceId,
  }) async {
    _ensureConnected();

    return await _client!.device.isDeviceAuthorized(
      vaultId: vaultId,
      deviceId: deviceId,
    );
  }

  /// Get all devices registered to the vault.
  Future<List<Device>> getDevices(String vaultId) async {
    _ensureConnected();
    return await _client!.device.getDevices(vaultId: vaultId);
  }

  // ============================================================
  // SYNC OPERATIONS
  // ============================================================

  /// Get changes from server since last sync.
  Future<SyncResponse> getChanges({
    required String vaultId,
    required String deviceId,
    DateTime? lastSyncAt,
    List<String>? objectTypes,
  }) async {
    _ensureConnected();

    return await _client!.sync.getChanges(
      vaultId: vaultId,
      deviceId: deviceId,
      lastSyncAt: lastSyncAt,
      objectTypes: objectTypes,
    );
  }

  /// Push local changes to server.
  Future<SyncResult> pushChanges({
    required String vaultId,
    required String deviceId,
    required List<CipherBlob> blobs,
  }) async {
    _ensureConnected();

    return await _client!.sync.pushChanges(
      vaultId: vaultId,
      deviceId: deviceId,
      blobs: blobs,
    );
  }

  /// Get specific blobs by their IDs.
  Future<List<CipherBlob>> getBlobs({
    required String vaultId,
    required String deviceId,
    required List<String> objectIds,
  }) async {
    _ensureConnected();

    return await _client!.sync.getBlobs(
      vaultId: vaultId,
      deviceId: deviceId,
      objectIds: objectIds,
    );
  }

  /// Delete blobs on server (soft delete).
  Future<int> deleteBlobs({
    required String vaultId,
    required String deviceId,
    required List<String> objectIds,
  }) async {
    _ensureConnected();

    return await _client!.sync.deleteBlobs(
      vaultId: vaultId,
      deviceId: deviceId,
      objectIds: objectIds,
    );
  }

  // ============================================================
  // BACKUP OPERATIONS
  // ============================================================

  /// Create a cloud backup.
  Future<CloudBackup> createCloudBackup({
    required String vaultId,
    required String deviceId,
    required String backupId,
    required Uint8List encryptedData,
    String? label,
  }) async {
    _ensureConnected();

    return await _client!.backup.createBackup(
      vaultId: vaultId,
      deviceId: deviceId,
      backupId: backupId,
      encryptedData: ByteData.sublistView(encryptedData),
      label: label,
    );
  }

  /// List cloud backups.
  Future<List<CloudBackup>> listCloudBackups({
    required String vaultId,
    required String deviceId,
  }) async {
    _ensureConnected();

    return await _client!.backup.listBackups(
      vaultId: vaultId,
      deviceId: deviceId,
    );
  }

  /// Download a cloud backup.
  Future<Uint8List?> downloadCloudBackup({
    required String vaultId,
    required String deviceId,
    required String backupId,
  }) async {
    _ensureConnected();

    final data = await _client!.backup.downloadBackup(
      vaultId: vaultId,
      deviceId: deviceId,
      backupId: backupId,
    );

    return data?.buffer.asUint8List();
  }

  /// Delete a cloud backup.
  Future<bool> deleteCloudBackup({
    required String vaultId,
    required String deviceId,
    required String backupId,
  }) async {
    _ensureConnected();

    return await _client!.backup.deleteBackup(
      vaultId: vaultId,
      deviceId: deviceId,
      backupId: backupId,
    );
  }

  // ============================================================
  // ENCRYPTION HELPERS
  // ============================================================

  /// Encrypt data for sync.
  Future<CipherBlob> encryptForSync({
    required String objectId,
    required String objectType,
    required Uint8List plaintext,
    required Uint8List vaultRootKey,
    required String vaultId,
    required String deviceId,
    required int version,
  }) async {
    // Generate a new DEK for this object
    final dek = _cryptoService.generateDek();

    // Encrypt the content
    final ciphertext = await _cryptoService.encryptContent(
      plaintext: plaintext,
      dek: dek,
    );

    // Encrypt the DEK with the vault root key
    final encryptedDek = await _cryptoService.encryptDek(
      dek: dek,
      vaultRootKey: vaultRootKey,
    );

    return CipherBlob(
      vaultId: vaultId,
      objectId: objectId,
      objectType: objectType,
      ciphertext: ByteData.sublistView(ciphertext),
      encryptedDek: ByteData.sublistView(encryptedDek),
      version: version,
      lastModified: DateTime.now().toUtc(),
      lastModifiedBy: deviceId,
      isDeleted: false,
    );
  }

  /// Decrypt data from sync.
  Future<Uint8List> decryptFromSync({
    required CipherBlob blob,
    required Uint8List vaultRootKey,
  }) async {
    // Decrypt the DEK
    final dek = await _cryptoService.decryptDek(
      encryptedDek: blob.encryptedDek.buffer.asUint8List(),
      vaultRootKey: vaultRootKey,
    );

    // Decrypt the content
    return await _cryptoService.decryptContent(
      ciphertext: blob.ciphertext.buffer.asUint8List(),
      dek: dek,
    );
  }

  // ============================================================
  // HELPERS
  // ============================================================

  void _ensureConnected() {
    if (_client == null) {
      throw SyncException(
        code: 'NOT_INITIALIZED',
        message: 'Sync service not initialized',
      );
    }
    if (!_isConnected) {
      throw SyncException(code: 'OFFLINE', message: 'No network connection');
    }
  }
}
