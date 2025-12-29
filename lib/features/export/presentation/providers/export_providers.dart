import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../encryption/providers/crypto_providers.dart';
import '../../../binder/presentation/providers/record_providers.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../life_log/domain/entities/life_log_entry.dart';
import '../../../life_log/presentation/providers/life_log_providers.dart';
import '../../../vault/presentation/providers/vault_providers.dart';
import '../../data/services/backup_service.dart';
import '../../data/services/pdf_export_service.dart';
import '../../domain/entities/export_entities.dart';

part 'export_providers.g.dart';

/// Provider for PdfExportService.
@riverpod
PdfExportService pdfExportService(Ref ref) {
  return PdfExportService();
}

/// Provider for BackupService.
@riverpod
BackupService backupService(Ref ref) {
  final cryptoService = ref.watch(cryptoServiceProvider);
  return BackupService(cryptoService: cryptoService);
}

/// Notifier for export operations.
class ExportNotifier extends StateNotifier<ExportState> {
  final PdfExportService _pdfService;
  final BackupService _backupService;
  final Ref _ref;

  ExportNotifier({
    required PdfExportService pdfService,
    required BackupService backupService,
    required Ref ref,
  })  : _pdfService = pdfService,
        _backupService = backupService,
        _ref = ref,
        super(const ExportState.idle());

  /// Generate an emergency PDF export.
  Future<ExportResult?> generateEmergencyPdf(ExportConfig config) async {
    state = const ExportState.preparing();

    try {
      // Get all records
      final records = await _ref.read(allRecordsProvider.future);
      final lifeLogEntriesAsync = _ref.read(allLifeLogEntriesProvider);
      final lifeLogEntries = lifeLogEntriesAsync.valueOrNull ?? <LifeLogEntryModel>[];

      state = const ExportState.exporting(
        progress: 0.0,
        currentItem: 'Starting export...',
      );

      final result = await _pdfService.generateEmergencyPdf(
        records: records,
        lifeLogEntries: lifeLogEntries,
        config: config,
        onProgress: (progress, item) {
          state = ExportState.exporting(
            progress: progress,
            currentItem: item,
          );
        },
      );

      state = ExportState.completed(
        filePath: result.filePath,
        fileSize: result.fileSize,
      );

      return result;
    } catch (e) {
      state = ExportState.error(message: e.toString());
      return null;
    }
  }

  /// Create an encrypted backup.
  Future<ExportResult?> createBackup({String? customPassword}) async {
    state = const ExportState.preparing();

    try {
      // Get all data
      final cards = await _ref.read(allCardsProvider.future);
      final records = await _ref.read(allRecordsProvider.future);
      final lifeLogEntriesAsync = _ref.read(allLifeLogEntriesProvider);
      final lifeLogEntries = lifeLogEntriesAsync.valueOrNull ?? <LifeLogEntryModel>[];

      final vaultRootKey = _ref.read(vaultRootKeyProvider);
      if (vaultRootKey == null) {
        throw Exception('Vault is locked');
      }

      state = const ExportState.exporting(
        progress: 0.0,
        currentItem: 'Starting backup...',
      );

      final result = await _backupService.createBackup(
        cards: cards,
        records: records,
        lifeLogEntries: lifeLogEntries,
        links: [], // Simplified for now
        vaultRootKey: vaultRootKey,
        customPassword: customPassword,
        onProgress: (progress, item) {
          state = ExportState.exporting(
            progress: progress,
            currentItem: item,
          );
        },
      );

      state = ExportState.completed(
        filePath: result.filePath,
        fileSize: result.fileSize,
      );

      return result;
    } catch (e) {
      state = ExportState.error(message: e.toString());
      return null;
    }
  }

  /// Restore from a backup file.
  Future<BackupData?> restoreBackup({
    required String filePath,
    String? customPassword,
  }) async {
    state = const ExportState.preparing();

    try {
      final vaultRootKey = _ref.read(vaultRootKeyProvider);
      if (vaultRootKey == null) {
        throw Exception('Vault is locked');
      }

      state = const ExportState.exporting(
        progress: 0.0,
        currentItem: 'Reading backup...',
      );

      final backupData = await _backupService.restoreBackup(
        filePath: filePath,
        vaultRootKey: vaultRootKey,
        customPassword: customPassword,
        onProgress: (progress, item) {
          state = ExportState.exporting(
            progress: progress,
            currentItem: item,
          );
        },
      );

      state = ExportState.completed(
        filePath: filePath,
        fileSize: 0,
      );

      return backupData;
    } catch (e) {
      state = ExportState.error(message: e.toString());
      return null;
    }
  }

  /// Validate a backup file.
  Future<BackupInfo?> validateBackup(String filePath) async {
    try {
      return await _backupService.validateBackup(filePath);
    } catch (e) {
      state = ExportState.error(message: e.toString());
      return null;
    }
  }

  /// Reset state to idle.
  void reset() {
    state = const ExportState.idle();
  }
}

/// Provider for export notifier.
final exportNotifierProvider =
    StateNotifierProvider<ExportNotifier, ExportState>((ref) {
  final pdfService = ref.watch(pdfExportServiceProvider);
  final backupService = ref.watch(backupServiceProvider);

  return ExportNotifier(
    pdfService: pdfService,
    backupService: backupService,
    ref: ref,
  );
});

/// Provider for default export config.
@riverpod
ExportConfig defaultExportConfig(Ref ref) {
  return const ExportConfig(
    type: ExportType.emergencyPdf,
    categories: {
      ExportCategory.contacts,
      ExportCategory.medical,
      ExportCategory.financial,
      ExportCategory.documents,
    },
    includeAttachments: false,
    redactSensitive: true,
  );
}
