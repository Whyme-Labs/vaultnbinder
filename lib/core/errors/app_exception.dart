/// Base class for all app exceptions.
abstract class AppException implements Exception {
  final String code;
  final String message;
  final String? userMessage;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const AppException({
    required this.code,
    required this.message,
    this.userMessage,
    this.originalError,
    this.stackTrace,
  });

  /// Get a user-friendly message for display.
  String get displayMessage => userMessage ?? message;

  @override
  String toString() => '$runtimeType($code): $message';
}

/// Exception thrown during vault operations.
class VaultException extends AppException {
  const VaultException({
    required super.code,
    required super.message,
    super.userMessage,
    super.originalError,
    super.stackTrace,
  });

  // Common vault exceptions
  factory VaultException.wrongPasscode() => const VaultException(
        code: 'WRONG_PASSCODE',
        message: 'The passcode is incorrect',
        userMessage: 'Incorrect passcode. Please try again.',
      );

  factory VaultException.biometricsNotEnrolled() => const VaultException(
        code: 'BIOMETRICS_NOT_ENROLLED',
        message: 'No biometrics enrolled on device',
        userMessage: 'Please set up Face ID or fingerprint in your device settings.',
      );

  factory VaultException.biometricsFailed() => const VaultException(
        code: 'BIOMETRICS_FAILED',
        message: 'Biometric authentication failed',
        userMessage: 'Biometric authentication failed. Please try again or use your passcode.',
      );

  factory VaultException.vaultLocked() => const VaultException(
        code: 'VAULT_LOCKED',
        message: 'Vault is locked',
        userMessage: 'Please unlock your vault to continue.',
      );

  factory VaultException.noVault() => const VaultException(
        code: 'NO_VAULT',
        message: 'No vault exists',
        userMessage: 'Please create a vault first.',
      );
}

/// Exception thrown during sync operations.
class SyncException extends AppException {
  const SyncException({
    required super.code,
    required super.message,
    super.userMessage,
    super.originalError,
    super.stackTrace,
  });

  // Common sync exceptions
  factory SyncException.noConnection() => const SyncException(
        code: 'NO_CONNECTION',
        message: 'No network connection',
        userMessage: 'No internet connection. Your changes will sync when you\'re back online.',
      );

  factory SyncException.serverError() => const SyncException(
        code: 'SERVER_ERROR',
        message: 'Server error',
        userMessage: 'Unable to connect to server. Please try again later.',
      );

  factory SyncException.conflict(String objectId) => SyncException(
        code: 'CONFLICT',
        message: 'Sync conflict for object $objectId',
        userMessage: 'A sync conflict occurred. Please resolve it in the sync settings.',
      );

  factory SyncException.unauthorized() => const SyncException(
        code: 'UNAUTHORIZED',
        message: 'Device not authorized',
        userMessage: 'This device is not authorized to sync. Please re-register.',
      );
}

/// Exception thrown during encryption operations.
class CryptoException extends AppException {
  const CryptoException({
    required super.code,
    required super.message,
    super.userMessage,
    super.originalError,
    super.stackTrace,
  });

  factory CryptoException.decryptionFailed() => const CryptoException(
        code: 'DECRYPTION_FAILED',
        message: 'Failed to decrypt data',
        userMessage: 'Unable to decrypt this item. It may be corrupted.',
      );

  factory CryptoException.encryptionFailed() => const CryptoException(
        code: 'ENCRYPTION_FAILED',
        message: 'Failed to encrypt data',
        userMessage: 'Unable to encrypt this item. Please try again.',
      );

  factory CryptoException.keyDerivationFailed() => const CryptoException(
        code: 'KEY_DERIVATION_FAILED',
        message: 'Failed to derive key',
        userMessage: 'Unable to unlock vault. Please check your passcode.',
      );
}

/// Exception thrown during database operations.
class DatabaseException extends AppException {
  const DatabaseException({
    required super.code,
    required super.message,
    super.userMessage,
    super.originalError,
    super.stackTrace,
  });

  factory DatabaseException.notFound(String type, String id) => DatabaseException(
        code: 'NOT_FOUND',
        message: '$type with id $id not found',
        userMessage: 'The requested item could not be found.',
      );

  factory DatabaseException.saveFailed() => const DatabaseException(
        code: 'SAVE_FAILED',
        message: 'Failed to save data',
        userMessage: 'Unable to save changes. Please try again.',
      );

  factory DatabaseException.deleteFailed() => const DatabaseException(
        code: 'DELETE_FAILED',
        message: 'Failed to delete data',
        userMessage: 'Unable to delete item. Please try again.',
      );

  factory DatabaseException.corruptedData() => const DatabaseException(
        code: 'CORRUPTED_DATA',
        message: 'Data is corrupted',
        userMessage: 'This item appears to be corrupted and cannot be loaded.',
      );
}

/// Exception thrown during AI operations.
class AIException extends AppException {
  const AIException({
    required super.code,
    required super.message,
    super.userMessage,
    super.originalError,
    super.stackTrace,
  });

  factory AIException.modelNotLoaded() => const AIException(
        code: 'MODEL_NOT_LOADED',
        message: 'AI model not loaded',
        userMessage: 'Please download the AI model in Settings first.',
      );

  factory AIException.inferenceFailed() => const AIException(
        code: 'INFERENCE_FAILED',
        message: 'AI inference failed',
        userMessage: 'AI processing failed. Please try again.',
      );

  factory AIException.downloadFailed() => const AIException(
        code: 'DOWNLOAD_FAILED',
        message: 'Failed to download AI model',
        userMessage: 'Unable to download AI model. Check your internet connection.',
      );
}

/// Exception thrown during export operations.
class ExportException extends AppException {
  const ExportException({
    required super.code,
    required super.message,
    super.userMessage,
    super.originalError,
    super.stackTrace,
  });

  factory ExportException.pdfGenerationFailed() => const ExportException(
        code: 'PDF_GENERATION_FAILED',
        message: 'Failed to generate PDF',
        userMessage: 'Unable to create PDF. Please try again.',
      );

  factory ExportException.backupFailed() => const ExportException(
        code: 'BACKUP_FAILED',
        message: 'Backup creation failed',
        userMessage: 'Unable to create backup. Please try again.',
      );

  factory ExportException.restoreFailed() => const ExportException(
        code: 'RESTORE_FAILED',
        message: 'Restore failed',
        userMessage: 'Unable to restore from backup. The backup may be corrupted or from a different vault.',
      );
}
