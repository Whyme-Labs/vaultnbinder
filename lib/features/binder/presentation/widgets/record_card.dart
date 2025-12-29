import 'package:flutter/material.dart';

import '../../domain/entities/record_entity.dart';

/// A card widget displaying a record summary.
class RecordCard extends StatelessWidget {
  final RecordModel record;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const RecordCard({
    super.key,
    required this.record,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Type icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getTypeColor(colorScheme).withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getTypeIcon(),
                  color: _getTypeColor(colorScheme),
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getSubtitle(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Chevron
              Icon(
                Icons.chevron_right,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getTypeIcon() {
    switch (record.recordType) {
      case RecordType.asset:
        return Icons.account_balance_wallet;
      case RecordType.liability:
        return Icons.credit_card;
      case RecordType.coverage:
        return Icons.shield;
      case RecordType.contact:
        return Icons.person;
      case RecordType.medical:
        return Icons.medical_services;
      case RecordType.credential:
        return Icons.key;
      case RecordType.document:
        return Icons.description;
      case RecordType.custom:
        return Icons.folder;
    }
  }

  Color _getTypeColor(ColorScheme colorScheme) {
    switch (record.recordType) {
      case RecordType.asset:
        return Colors.green;
      case RecordType.liability:
        return Colors.red;
      case RecordType.coverage:
        return Colors.blue;
      case RecordType.contact:
        return Colors.purple;
      case RecordType.medical:
        return Colors.pink;
      case RecordType.credential:
        return Colors.orange;
      case RecordType.document:
        return Colors.teal;
      case RecordType.custom:
        return colorScheme.primary;
    }
  }

  String _getSubtitle() {
    return record.data.when(
      asset: (type, institution, accountNumber, description, value, currency,
          location, notes, attachmentIds) {
        if (institution != null && institution.isNotEmpty) return institution;
        if (type != null && type.isNotEmpty) return _formatAssetType(type);
        return 'Asset';
      },
      liability: (type, institution, accountNumber, originalAmount,
          currentBalance, interestRate, monthlyPayment, dueDate, currency,
          notes, attachmentIds) {
        if (institution != null && institution.isNotEmpty) return institution;
        if (type != null && type.isNotEmpty) return _formatLiabilityType(type);
        return 'Liability';
      },
      coverage: (type, provider, policyNumber, premium, premiumFrequency,
          effectiveDate, expirationDate, coverageAmount, deductible,
          beneficiary, agentName, agentPhone, notes, attachmentIds) {
        if (provider != null && provider.isNotEmpty) return provider;
        if (type != null && type.isNotEmpty) return _formatCoverageType(type);
        return 'Coverage';
      },
      contact: (type, firstName, lastName, company, role, phone, email, address,
          relationship, birthday, notes, attachmentIds) {
        if (company != null && company.isNotEmpty) return company;
        if (relationship != null && relationship.isNotEmpty) return relationship;
        if (type != null && type.isNotEmpty) return _formatContactType(type);
        return 'Contact';
      },
      medical: (type, name, description, provider, date, dosage, frequency,
          severity, notes, attachmentIds) {
        if (provider != null && provider.isNotEmpty) return provider;
        if (type != null && type.isNotEmpty) return _formatMedicalType(type);
        return 'Medical';
      },
      credential: (type, service, username, password, url, apiKey, secretKey,
          expirationDate, twoFactorMethod, recoveryInfo, notes, attachmentIds) {
        if (service != null && service.isNotEmpty) return service;
        if (type != null && type.isNotEmpty) return _formatCredentialType(type);
        return 'Credential';
      },
      document: (type, issuer, documentNumber, issueDate, expirationDate,
          location, description, notes, attachmentIds) {
        if (issuer != null && issuer.isNotEmpty) return issuer;
        if (type != null && type.isNotEmpty) return _formatDocumentType(type);
        return 'Document';
      },
      custom: (fields, notes, attachmentIds) {
        return 'Custom Record';
      },
    );
  }

  String _formatAssetType(String type) {
    switch (type) {
      case 'bank_account':
        return 'Bank Account';
      case 'investment':
        return 'Investment';
      case 'property':
        return 'Property';
      case 'vehicle':
        return 'Vehicle';
      default:
        return type;
    }
  }

  String _formatLiabilityType(String type) {
    switch (type) {
      case 'mortgage':
        return 'Mortgage';
      case 'loan':
        return 'Loan';
      case 'credit_card':
        return 'Credit Card';
      default:
        return type;
    }
  }

  String _formatCoverageType(String type) {
    switch (type) {
      case 'health':
        return 'Health Insurance';
      case 'life':
        return 'Life Insurance';
      case 'auto':
        return 'Auto Insurance';
      case 'home':
        return 'Home Insurance';
      case 'umbrella':
        return 'Umbrella Policy';
      default:
        return type;
    }
  }

  String _formatContactType(String type) {
    switch (type) {
      case 'family':
        return 'Family';
      case 'friend':
        return 'Friend';
      case 'professional':
        return 'Professional';
      case 'emergency':
        return 'Emergency Contact';
      default:
        return type;
    }
  }

  String _formatMedicalType(String type) {
    switch (type) {
      case 'condition':
        return 'Medical Condition';
      case 'medication':
        return 'Medication';
      case 'allergy':
        return 'Allergy';
      case 'procedure':
        return 'Procedure';
      case 'provider':
        return 'Healthcare Provider';
      default:
        return type;
    }
  }

  String _formatCredentialType(String type) {
    switch (type) {
      case 'login':
        return 'Login';
      case 'api_key':
        return 'API Key';
      case 'certificate':
        return 'Certificate';
      case 'physical_key':
        return 'Physical Key';
      default:
        return type;
    }
  }

  String _formatDocumentType(String type) {
    switch (type) {
      case 'will':
        return 'Will';
      case 'deed':
        return 'Deed';
      case 'title':
        return 'Title';
      case 'certificate':
        return 'Certificate';
      case 'contract':
        return 'Contract';
      default:
        return type;
    }
  }
}
