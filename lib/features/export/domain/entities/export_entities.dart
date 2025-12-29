import 'package:freezed_annotation/freezed_annotation.dart';

part 'export_entities.freezed.dart';

/// Types of exports available.
enum ExportType {
  /// Redacted PDF for emergency access (no sensitive data).
  emergencyPdf,

  /// Full encrypted backup archive.
  encryptedBackup,

  /// Plain text export (requires confirmation).
  plainText,
}

/// Extension for export type display.
extension ExportTypeExtension on ExportType {
  String get displayName {
    switch (this) {
      case ExportType.emergencyPdf:
        return 'Emergency PDF';
      case ExportType.encryptedBackup:
        return 'Encrypted Backup';
      case ExportType.plainText:
        return 'Plain Text Export';
    }
  }

  String get description {
    switch (this) {
      case ExportType.emergencyPdf:
        return 'A redacted PDF with essential information for emergencies. '
            'Sensitive data like passwords and account numbers are hidden.';
      case ExportType.encryptedBackup:
        return 'A fully encrypted backup of all your data. '
            'Can be restored with your vault password.';
      case ExportType.plainText:
        return 'Export all data as plain text. '
            'Warning: This includes sensitive information.';
    }
  }

  String get icon {
    switch (this) {
      case ExportType.emergencyPdf:
        return 'emergency';
      case ExportType.encryptedBackup:
        return 'lock';
      case ExportType.plainText:
        return 'text';
    }
  }
}

/// Categories of data to include in export.
enum ExportCategory {
  contacts,
  medical,
  financial,
  credentials,
  documents,
  lifeLog,
}

/// Extension for export category display.
extension ExportCategoryExtension on ExportCategory {
  String get displayName {
    switch (this) {
      case ExportCategory.contacts:
        return 'Emergency Contacts';
      case ExportCategory.medical:
        return 'Medical Information';
      case ExportCategory.financial:
        return 'Financial Accounts';
      case ExportCategory.credentials:
        return 'Credentials';
      case ExportCategory.documents:
        return 'Important Documents';
      case ExportCategory.lifeLog:
        return 'Life Log Entries';
    }
  }
}

/// Configuration for an export operation.
@freezed
sealed class ExportConfig with _$ExportConfig {
  const factory ExportConfig({
    required ExportType type,
    @Default({
      ExportCategory.contacts,
      ExportCategory.medical,
      ExportCategory.financial,
      ExportCategory.documents,
    })
    Set<ExportCategory> categories,
    @Default(true) bool includeAttachments,
    @Default(true) bool redactSensitive,
    String? customPassword, // For encrypted backup with different password
  }) = _ExportConfig;
}

/// State of an export operation.
@freezed
sealed class ExportState with _$ExportState {
  const factory ExportState.idle() = ExportStateIdle;
  const factory ExportState.preparing() = ExportStatePreparing;
  const factory ExportState.exporting({
    required double progress,
    required String currentItem,
  }) = ExportStateExporting;
  const factory ExportState.completed({
    required String filePath,
    required int fileSize,
  }) = ExportStateCompleted;
  const factory ExportState.error({
    required String message,
  }) = ExportStateError;
}

/// Result of an export operation.
@freezed
sealed class ExportResult with _$ExportResult {
  const factory ExportResult({
    required String filePath,
    required int fileSize,
    required ExportType type,
    required DateTime exportedAt,
    required int recordCount,
  }) = _ExportResult;
}

/// Redaction level for sensitive fields.
enum RedactionLevel {
  /// Show full value.
  none,

  /// Show only last 4 characters.
  partial,

  /// Replace with asterisks.
  full,

  /// Don't include field at all.
  exclude,
}

/// Configuration for field redaction in emergency PDF.
class RedactionConfig {
  /// Fields that should be fully redacted.
  static const fullyRedacted = {
    'password',
    'apiKey',
    'secretKey',
    'pin',
    'securityCode',
    'recoveryInfo',
  };

  /// Fields that should be partially redacted (show last 4).
  static const partiallyRedacted = {
    'accountNumber',
    'policyNumber',
    'documentNumber',
    'phone',
    'ssn',
  };

  /// Fields that should be excluded entirely.
  static const excluded = {
    'twoFactorMethod',
  };

  /// Get redaction level for a field name.
  static RedactionLevel getRedactionLevel(String fieldName) {
    final lower = fieldName.toLowerCase();

    if (fullyRedacted.any((f) => lower.contains(f.toLowerCase()))) {
      return RedactionLevel.full;
    }

    if (partiallyRedacted.any((f) => lower.contains(f.toLowerCase()))) {
      return RedactionLevel.partial;
    }

    if (excluded.any((f) => lower.contains(f.toLowerCase()))) {
      return RedactionLevel.exclude;
    }

    return RedactionLevel.none;
  }

  /// Apply redaction to a value.
  static String redact(String value, RedactionLevel level) {
    switch (level) {
      case RedactionLevel.none:
        return value;
      case RedactionLevel.partial:
        if (value.length <= 4) return '****';
        return '****${value.substring(value.length - 4)}';
      case RedactionLevel.full:
        return '********';
      case RedactionLevel.exclude:
        return '';
    }
  }
}
