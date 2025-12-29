import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/record_entity.dart';
import '../providers/record_providers.dart';

/// Screen showing record details.
class RecordDetailScreen extends ConsumerWidget {
  final String recordId;

  const RecordDetailScreen({super.key, required this.recordId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordAsync = ref.watch(recordByIdProvider(recordId));

    return recordAsync.when(
      data: (record) {
        if (record == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Record Not Found')),
            body: const Center(child: Text('This record no longer exists.')),
          );
        }
        return _RecordDetailContent(record: record);
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('Failed to load record: $error')),
      ),
    );
  }
}

class _RecordDetailContent extends ConsumerWidget {
  final RecordModel record;

  const _RecordDetailContent({required this.record});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final typeColor = _getTypeColor(record.recordType);

    return Scaffold(
      appBar: AppBar(
        title: Text(record.label),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              context.push('/binder/record/${record.id}/edit');
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'delete') {
                final confirmed = await _confirmDelete(context);
                if (confirmed && context.mounted) {
                  await ref.read(recordNotifierProvider.notifier).deleteRecord(record.id);
                  if (context.mounted) context.pop();
                }
              } else if (value == 'link') {
                context.push('/binder/record/${record.id}/link');
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'link',
                child: ListTile(
                  leading: Icon(Icons.link),
                  title: Text('Link Cards'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete, color: colorScheme.error),
                  title: Text('Delete', style: TextStyle(color: colorScheme.error)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: typeColor.withAlpha(30),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_getTypeIcon(record.recordType), size: 16, color: typeColor),
                  const SizedBox(width: 6),
                  Text(
                    record.recordType.singularName,
                    style: TextStyle(
                      color: typeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Record data fields
            _buildDataFields(context, record),
            const SizedBox(height: 24),
            // Linked cards section
            _buildLinkedCardsSection(context, ref),
            const SizedBox(height: 16),
            // Metadata
            _buildMetadata(context),
          ],
        ),
      ),
    );
  }

  Widget _buildDataFields(BuildContext context, RecordModel record) {
    return record.data.when(
      asset: (type, institution, accountNumber, description, value, currency,
          location, notes, attachmentIds) {
        return _FieldsCard(
          fields: [
            if (type != null) _FieldRow('Type', _formatAssetType(type)),
            if (institution != null) _FieldRow('Institution', institution),
            if (accountNumber != null) _FieldRow('Account #', _maskAccountNumber(accountNumber)),
            if (description != null) _FieldRow('Description', description),
            if (value != null) _FieldRow('Value', _formatCurrency(value, currency)),
            if (location != null) _FieldRow('Location', location),
            if (notes != null) _FieldRow('Notes', notes, isMultiline: true),
          ],
        );
      },
      liability: (type, institution, accountNumber, originalAmount,
          currentBalance, interestRate, monthlyPayment, dueDate, currency,
          notes, attachmentIds) {
        return _FieldsCard(
          fields: [
            if (type != null) _FieldRow('Type', _formatLiabilityType(type)),
            if (institution != null) _FieldRow('Institution', institution),
            if (accountNumber != null) _FieldRow('Account #', _maskAccountNumber(accountNumber)),
            if (originalAmount != null) _FieldRow('Original Amount', _formatCurrency(originalAmount, currency)),
            if (currentBalance != null) _FieldRow('Current Balance', _formatCurrency(currentBalance, currency)),
            if (interestRate != null) _FieldRow('Interest Rate', '${interestRate.toStringAsFixed(2)}%'),
            if (monthlyPayment != null) _FieldRow('Monthly Payment', _formatCurrency(monthlyPayment, currency)),
            if (dueDate != null) _FieldRow('Due Date', _formatDate(dueDate)),
            if (notes != null) _FieldRow('Notes', notes, isMultiline: true),
          ],
        );
      },
      coverage: (type, provider, policyNumber, premium, premiumFrequency,
          effectiveDate, expirationDate, coverageAmount, deductible,
          beneficiary, agentName, agentPhone, notes, attachmentIds) {
        return _FieldsCard(
          fields: [
            if (type != null) _FieldRow('Type', _formatCoverageType(type)),
            if (provider != null) _FieldRow('Provider', provider),
            if (policyNumber != null) _FieldRow('Policy #', policyNumber),
            if (premium != null) _FieldRow('Premium', '${_formatCurrency(premium, null)} ${premiumFrequency ?? ''}'),
            if (effectiveDate != null) _FieldRow('Effective Date', _formatDate(effectiveDate)),
            if (expirationDate != null) _FieldRow('Expiration', _formatDate(expirationDate)),
            if (coverageAmount != null) _FieldRow('Coverage Amount', _formatCurrency(coverageAmount, null)),
            if (deductible != null) _FieldRow('Deductible', _formatCurrency(deductible, null)),
            if (beneficiary != null) _FieldRow('Beneficiary', beneficiary),
            if (agentName != null) _FieldRow('Agent', agentName),
            if (agentPhone != null) _FieldRow('Agent Phone', agentPhone),
            if (notes != null) _FieldRow('Notes', notes, isMultiline: true),
          ],
        );
      },
      contact: (type, firstName, lastName, company, role, phone, email, address,
          relationship, birthday, notes, attachmentIds) {
        final fullName = [firstName, lastName].whereType<String>().join(' ');
        return _FieldsCard(
          fields: [
            if (fullName.isNotEmpty) _FieldRow('Name', fullName),
            if (type != null) _FieldRow('Type', _formatContactType(type)),
            if (company != null) _FieldRow('Company', company),
            if (role != null) _FieldRow('Role', role),
            if (phone != null) _FieldRow('Phone', phone),
            if (email != null) _FieldRow('Email', email),
            if (address != null) _FieldRow('Address', address, isMultiline: true),
            if (relationship != null) _FieldRow('Relationship', relationship),
            if (birthday != null) _FieldRow('Birthday', _formatDate(birthday)),
            if (notes != null) _FieldRow('Notes', notes, isMultiline: true),
          ],
        );
      },
      medical: (type, name, description, provider, date, dosage, frequency,
          severity, notes, attachmentIds) {
        return _FieldsCard(
          fields: [
            if (type != null) _FieldRow('Type', _formatMedicalType(type)),
            if (name != null) _FieldRow('Name', name),
            if (description != null) _FieldRow('Description', description),
            if (provider != null) _FieldRow('Provider', provider),
            if (date != null) _FieldRow('Date', _formatDate(date)),
            if (dosage != null) _FieldRow('Dosage', dosage),
            if (frequency != null) _FieldRow('Frequency', frequency),
            if (severity != null) _FieldRow('Severity', severity),
            if (notes != null) _FieldRow('Notes', notes, isMultiline: true),
          ],
        );
      },
      credential: (type, service, username, password, url, apiKey, secretKey,
          expirationDate, twoFactorMethod, recoveryInfo, notes, attachmentIds) {
        return _FieldsCard(
          fields: [
            if (type != null) _FieldRow('Type', _formatCredentialType(type)),
            if (service != null) _FieldRow('Service', service),
            if (username != null) _FieldRow('Username', username),
            if (password != null) _FieldRow('Password', '••••••••', isSensitive: true),
            if (url != null) _FieldRow('URL', url),
            if (apiKey != null) _FieldRow('API Key', '••••••••', isSensitive: true),
            if (expirationDate != null) _FieldRow('Expires', _formatDate(expirationDate)),
            if (twoFactorMethod != null) _FieldRow('2FA Method', twoFactorMethod),
            if (notes != null) _FieldRow('Notes', notes, isMultiline: true),
          ],
        );
      },
      document: (type, issuer, documentNumber, issueDate, expirationDate,
          location, description, notes, attachmentIds) {
        return _FieldsCard(
          fields: [
            if (type != null) _FieldRow('Type', _formatDocumentType(type)),
            if (issuer != null) _FieldRow('Issuer', issuer),
            if (documentNumber != null) _FieldRow('Document #', documentNumber),
            if (issueDate != null) _FieldRow('Issue Date', _formatDate(issueDate)),
            if (expirationDate != null) _FieldRow('Expiration', _formatDate(expirationDate)),
            if (location != null) _FieldRow('Location', location),
            if (description != null) _FieldRow('Description', description),
            if (notes != null) _FieldRow('Notes', notes, isMultiline: true),
          ],
        );
      },
      custom: (fields, notes, attachmentIds) {
        return _FieldsCard(
          fields: [
            ...fields.entries.map((e) => _FieldRow(e.key, e.value.toString())),
            if (notes != null) _FieldRow('Notes', notes, isMultiline: true),
          ],
        );
      },
    );
  }

  Widget _buildLinkedCardsSection(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final linksAsync = ref.watch(linksForRecordProvider(record.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.link, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              'Linked Cards',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () {
                context.push('/binder/record/${record.id}/link');
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        linksAsync.when(
          data: (links) {
            if (links.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      'No cards linked yet',
                      style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                ),
              );
            }
            return Card(
              child: Column(
                children: links.map((link) {
                  return ListTile(
                    leading: const Icon(Icons.note),
                    title: Text('Card ${link.cardId.substring(0, 8)}...'),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () async {
                        await ref.read(recordNotifierProvider.notifier)
                            .unlinkCardFromRecord(link.id);
                      },
                    ),
                  );
                }).toList(),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Text('Failed to load links'),
        ),
      ],
    );
  }

  Widget _buildMetadata(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Created: ${_formatDateTime(record.createdAt)}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          'Updated: ${_formatDateTime(record.updatedAt)}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Record?'),
            content: const Text(
              'This action cannot be undone. The record will be permanently deleted.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }

  // Formatting helpers
  String _formatCurrency(double amount, String? currency) {
    final curr = currency ?? 'USD';
    return '\$${amount.toStringAsFixed(2)} $curr';
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.month}/${dt.day}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String _maskAccountNumber(String account) {
    if (account.length <= 4) return account;
    return '••••${account.substring(account.length - 4)}';
  }

  Color _getTypeColor(RecordType type) {
    switch (type) {
      case RecordType.asset: return Colors.green;
      case RecordType.liability: return Colors.red;
      case RecordType.coverage: return Colors.blue;
      case RecordType.contact: return Colors.purple;
      case RecordType.medical: return Colors.pink;
      case RecordType.credential: return Colors.orange;
      case RecordType.document: return Colors.teal;
      case RecordType.custom: return Colors.grey;
    }
  }

  IconData _getTypeIcon(RecordType type) {
    switch (type) {
      case RecordType.asset: return Icons.account_balance_wallet;
      case RecordType.liability: return Icons.credit_card;
      case RecordType.coverage: return Icons.shield;
      case RecordType.contact: return Icons.person;
      case RecordType.medical: return Icons.medical_services;
      case RecordType.credential: return Icons.key;
      case RecordType.document: return Icons.description;
      case RecordType.custom: return Icons.folder;
    }
  }

  String _formatAssetType(String type) => switch (type) {
    'bank_account' => 'Bank Account',
    'investment' => 'Investment',
    'property' => 'Property',
    'vehicle' => 'Vehicle',
    _ => type,
  };

  String _formatLiabilityType(String type) => switch (type) {
    'mortgage' => 'Mortgage',
    'loan' => 'Loan',
    'credit_card' => 'Credit Card',
    _ => type,
  };

  String _formatCoverageType(String type) => switch (type) {
    'health' => 'Health Insurance',
    'life' => 'Life Insurance',
    'auto' => 'Auto Insurance',
    'home' => 'Home Insurance',
    'umbrella' => 'Umbrella Policy',
    _ => type,
  };

  String _formatContactType(String type) => switch (type) {
    'family' => 'Family',
    'friend' => 'Friend',
    'professional' => 'Professional',
    'emergency' => 'Emergency Contact',
    _ => type,
  };

  String _formatMedicalType(String type) => switch (type) {
    'condition' => 'Medical Condition',
    'medication' => 'Medication',
    'allergy' => 'Allergy',
    'procedure' => 'Procedure',
    'provider' => 'Healthcare Provider',
    _ => type,
  };

  String _formatCredentialType(String type) => switch (type) {
    'login' => 'Login',
    'api_key' => 'API Key',
    'certificate' => 'Certificate',
    'physical_key' => 'Physical Key',
    _ => type,
  };

  String _formatDocumentType(String type) => switch (type) {
    'will' => 'Will',
    'deed' => 'Deed',
    'title' => 'Title',
    'certificate' => 'Certificate',
    'contract' => 'Contract',
    _ => type,
  };
}

class _FieldsCard extends StatelessWidget {
  final List<_FieldRow> fields;

  const _FieldsCard({required this.fields});

  @override
  Widget build(BuildContext context) {
    if (fields.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Text(
              'No data',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: fields.map((field) => field.build(context)).toList(),
        ),
      ),
    );
  }
}

class _FieldRow {
  final String label;
  final String value;
  final bool isMultiline;
  final bool isSensitive;

  const _FieldRow(this.label, this.value, {this.isMultiline = false, this.isSensitive = false});

  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (isMultiline) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(value, style: theme.textTheme.bodyMedium),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
