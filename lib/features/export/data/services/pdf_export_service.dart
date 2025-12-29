import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../binder/domain/entities/record_entity.dart';
import '../../../life_log/domain/entities/life_log_entry.dart';
import '../../domain/entities/export_entities.dart';

/// Service for generating emergency PDF exports.
class PdfExportService {
  final _dateFormat = DateFormat('MMM d, yyyy');
  final _dateTimeFormat = DateFormat('MMM d, yyyy h:mm a');

  /// Generate an emergency PDF with redacted sensitive information.
  Future<ExportResult> generateEmergencyPdf({
    required List<RecordModel> records,
    required List<LifeLogEntryModel> lifeLogEntries,
    required ExportConfig config,
    void Function(double progress, String item)? onProgress,
  }) async {
    final pdf = pw.Document();

    // Title page
    pdf.addPage(_buildTitlePage());

    int processedItems = 0;
    final totalItems = records.length + (config.categories.contains(ExportCategory.lifeLog) ? lifeLogEntries.length : 0);

    // Group records by type
    final recordsByType = <RecordType, List<RecordModel>>{};
    for (final record in records) {
      final type = record.recordType;

      // Check if this category is included
      if (!_shouldIncludeRecordType(type, config.categories)) continue;

      recordsByType.putIfAbsent(type, () => []).add(record);
      processedItems++;
      onProgress?.call(processedItems / totalItems, record.label);
    }

    // Add sections for each record type
    if (config.categories.contains(ExportCategory.contacts)) {
      final contacts = recordsByType[RecordType.contact] ?? [];
      if (contacts.isNotEmpty) {
        pdf.addPage(_buildContactsSection(contacts, config.redactSensitive));
      }
    }

    if (config.categories.contains(ExportCategory.medical)) {
      final medical = recordsByType[RecordType.medical] ?? [];
      if (medical.isNotEmpty) {
        pdf.addPage(_buildMedicalSection(medical, config.redactSensitive));
      }
    }

    if (config.categories.contains(ExportCategory.financial)) {
      final assets = recordsByType[RecordType.asset] ?? [];
      final liabilities = recordsByType[RecordType.liability] ?? [];
      final coverages = recordsByType[RecordType.coverage] ?? [];
      if (assets.isNotEmpty || liabilities.isNotEmpty || coverages.isNotEmpty) {
        pdf.addPage(_buildFinancialSection(
          assets,
          liabilities,
          coverages,
          config.redactSensitive,
        ));
      }
    }

    if (config.categories.contains(ExportCategory.credentials)) {
      final credentials = recordsByType[RecordType.credential] ?? [];
      if (credentials.isNotEmpty) {
        pdf.addPage(_buildCredentialsSection(credentials, config.redactSensitive));
      }
    }

    if (config.categories.contains(ExportCategory.documents)) {
      final documents = recordsByType[RecordType.document] ?? [];
      if (documents.isNotEmpty) {
        pdf.addPage(_buildDocumentsSection(documents, config.redactSensitive));
      }
    }

    // Life log entries
    if (config.categories.contains(ExportCategory.lifeLog) && lifeLogEntries.isNotEmpty) {
      final recentEntries = lifeLogEntries.take(20).toList(); // Last 20 entries
      pdf.addPage(_buildLifeLogSection(recentEntries));
    }

    // Save PDF
    final outputDir = await getApplicationDocumentsDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final filePath = '${outputDir.path}/emergency_pack_$timestamp.pdf';

    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    final fileSize = await file.length();

    return ExportResult(
      filePath: filePath,
      fileSize: fileSize,
      type: ExportType.emergencyPdf,
      exportedAt: DateTime.now(),
      recordCount: processedItems,
    );
  }

  bool _shouldIncludeRecordType(RecordType type, Set<ExportCategory> categories) {
    switch (type) {
      case RecordType.contact:
        return categories.contains(ExportCategory.contacts);
      case RecordType.medical:
        return categories.contains(ExportCategory.medical);
      case RecordType.asset:
      case RecordType.liability:
      case RecordType.coverage:
        return categories.contains(ExportCategory.financial);
      case RecordType.credential:
        return categories.contains(ExportCategory.credentials);
      case RecordType.document:
        return categories.contains(ExportCategory.documents);
      case RecordType.custom:
        return true; // Include custom in documents
    }
  }

  pw.Page _buildTitlePage() {
    return pw.Page(
      pageFormat: PdfPageFormat.letter,
      build: (context) {
        return pw.Center(
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Text(
                'EMERGENCY INFORMATION PACK',
                style: pw.TextStyle(
                  fontSize: 28,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'Just-in-Case Document',
                style: const pw.TextStyle(
                  fontSize: 18,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 40),
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.red, width: 2),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  children: [
                    pw.Text(
                      'IMPORTANT',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.red,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'This document contains personal information.\n'
                      'Sensitive data has been redacted for security.\n'
                      'Keep this document in a secure location.',
                      textAlign: pw.TextAlign.center,
                      style: const pw.TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 40),
              pw.Text(
                'Generated: ${_dateTimeFormat.format(DateTime.now())}',
                style: const pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  pw.Page _buildContactsSection(List<RecordModel> contacts, bool redact) {
    return pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      header: (context) => _buildSectionHeader('Emergency Contacts'),
      build: (context) {
        return contacts.map((record) {
          final data = record.data;
          if (data is! ContactData) return pw.SizedBox();

          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 16),
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  record.label,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                if (data.relationship != null)
                  _buildField('Relationship', data.relationship!),
                if (data.phone != null)
                  _buildField('Phone', _redactIfNeeded(data.phone!, 'phone', redact)),
                if (data.email != null)
                  _buildField('Email', data.email!),
                if (data.address != null)
                  _buildField('Address', data.address!),
                if (data.notes != null)
                  _buildField('Notes', data.notes!),
              ],
            ),
          );
        }).toList();
      },
    );
  }

  pw.Page _buildMedicalSection(List<RecordModel> medical, bool redact) {
    return pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      header: (context) => _buildSectionHeader('Medical Information'),
      build: (context) {
        return medical.map((record) {
          final data = record.data;
          if (data is! MedicalData) return pw.SizedBox();

          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 16),
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  record.label,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                if (data.medicalType != null)
                  _buildField('Type', data.medicalType!),
                if (data.name != null)
                  _buildField('Name', data.name!),
                if (data.description != null)
                  _buildField('Description', data.description!),
                if (data.provider != null)
                  _buildField('Provider', data.provider!),
                if (data.dosage != null)
                  _buildField('Dosage', data.dosage!),
                if (data.frequency != null)
                  _buildField('Frequency', data.frequency!),
                if (data.severity != null)
                  _buildField('Severity', data.severity!),
                if (data.notes != null)
                  _buildField('Notes', data.notes!),
              ],
            ),
          );
        }).toList();
      },
    );
  }

  pw.Page _buildFinancialSection(
    List<RecordModel> assets,
    List<RecordModel> liabilities,
    List<RecordModel> coverages,
    bool redact,
  ) {
    return pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      header: (context) => _buildSectionHeader('Financial Information'),
      build: (context) {
        final widgets = <pw.Widget>[];

        // Assets
        if (assets.isNotEmpty) {
          widgets.add(_buildSubsectionHeader('Assets'));
          widgets.addAll(assets.map((record) {
            final data = record.data;
            if (data is! AssetData) return pw.SizedBox();

            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 12),
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.green100),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(record.label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 4),
                  if (data.institution != null)
                    _buildField('Institution', data.institution!),
                  if (data.accountNumber != null)
                    _buildField('Account', _redactIfNeeded(data.accountNumber!, 'accountNumber', redact)),
                  if (data.location != null)
                    _buildField('Location', data.location!),
                ],
              ),
            );
          }));
        }

        // Liabilities
        if (liabilities.isNotEmpty) {
          widgets.add(_buildSubsectionHeader('Liabilities'));
          widgets.addAll(liabilities.map((record) {
            final data = record.data;
            if (data is! LiabilityData) return pw.SizedBox();

            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 12),
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.red100),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(record.label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 4),
                  if (data.institution != null)
                    _buildField('Institution', data.institution!),
                  if (data.accountNumber != null)
                    _buildField('Account', _redactIfNeeded(data.accountNumber!, 'accountNumber', redact)),
                ],
              ),
            );
          }));
        }

        // Coverage/Insurance
        if (coverages.isNotEmpty) {
          widgets.add(_buildSubsectionHeader('Insurance'));
          widgets.addAll(coverages.map((record) {
            final data = record.data;
            if (data is! CoverageData) return pw.SizedBox();

            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 12),
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.blue100),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(record.label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 4),
                  if (data.provider != null)
                    _buildField('Provider', data.provider!),
                  if (data.policyNumber != null)
                    _buildField('Policy #', _redactIfNeeded(data.policyNumber!, 'policyNumber', redact)),
                  if (data.agentName != null)
                    _buildField('Agent', data.agentName!),
                  if (data.agentPhone != null)
                    _buildField('Agent Phone', _redactIfNeeded(data.agentPhone!, 'phone', redact)),
                ],
              ),
            );
          }));
        }

        return widgets;
      },
    );
  }

  pw.Page _buildCredentialsSection(List<RecordModel> credentials, bool redact) {
    return pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      header: (context) => _buildSectionHeader('Credentials (Redacted)'),
      build: (context) {
        return credentials.map((record) {
          final data = record.data;
          if (data is! CredentialData) return pw.SizedBox();

          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 16),
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.orange100),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  record.label,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                if (data.service != null)
                  _buildField('Service', data.service!),
                if (data.username != null)
                  _buildField('Username', data.username!),
                _buildField('Password', redact ? '********' : (data.password ?? 'Not set')),
                if (data.url != null)
                  _buildField('URL', data.url!),
                if (data.notes != null && !redact)
                  _buildField('Notes', data.notes!),
              ],
            ),
          );
        }).toList();
      },
    );
  }

  pw.Page _buildDocumentsSection(List<RecordModel> documents, bool redact) {
    return pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      header: (context) => _buildSectionHeader('Important Documents'),
      build: (context) {
        return documents.map((record) {
          final data = record.data;
          if (data is! DocumentData) return pw.SizedBox();

          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 16),
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  record.label,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                if (data.documentType != null)
                  _buildField('Type', data.documentType!),
                if (data.issuer != null)
                  _buildField('Issuer', data.issuer!),
                if (data.documentNumber != null)
                  _buildField('Document #', _redactIfNeeded(data.documentNumber!, 'documentNumber', redact)),
                if (data.location != null)
                  _buildField('Location', data.location!),
                if (data.expirationDate != null)
                  _buildField('Expires', _dateFormat.format(data.expirationDate!)),
                if (data.notes != null)
                  _buildField('Notes', data.notes!),
              ],
            ),
          );
        }).toList();
      },
    );
  }

  pw.Page _buildLifeLogSection(List<LifeLogEntryModel> entries) {
    return pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      header: (context) => _buildSectionHeader('Recent Life Log'),
      build: (context) {
        return entries.map((entry) {
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 12),
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.purple100),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      entry.title,
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text(
                      _dateFormat.format(entry.entryDate),
                      style: const pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey600,
                      ),
                    ),
                  ],
                ),
                if (entry.content.isNotEmpty) ...[
                  pw.SizedBox(height: 4),
                  pw.Text(
                    entry.preview,
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
              ],
            ),
          );
        }).toList();
      },
    );
  }

  pw.Widget _buildSectionHeader(String title) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 20),
      padding: const pw.EdgeInsets.only(bottom: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey400, width: 2)),
      ),
      child: pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 20,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  pw.Widget _buildSubsectionHeader(String title) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 16, bottom: 8),
      child: pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 16,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.grey700,
        ),
      ),
    );
  }

  pw.Widget _buildField(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 100,
            child: pw.Text(
              '$label:',
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 10,
                color: PdfColors.grey700,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: const pw.TextStyle(fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  String _redactIfNeeded(String value, String fieldName, bool shouldRedact) {
    if (!shouldRedact) return value;

    final level = RedactionConfig.getRedactionLevel(fieldName);
    return RedactionConfig.redact(value, level);
  }
}
