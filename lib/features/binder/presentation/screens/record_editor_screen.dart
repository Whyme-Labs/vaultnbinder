import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/record_entity.dart';
import '../providers/record_providers.dart';

/// Screen for creating or editing a record.
class RecordEditorScreen extends ConsumerStatefulWidget {
  final String? recordId;
  final RecordType? initialType;

  const RecordEditorScreen({
    super.key,
    this.recordId,
    this.initialType,
  });

  @override
  ConsumerState<RecordEditorScreen> createState() => _RecordEditorScreenState();
}

class _RecordEditorScreenState extends ConsumerState<RecordEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();

  late RecordType _selectedType;
  bool _isLoading = false;
  bool _hasChanges = false;

  // Form field controllers for common fields
  final Map<String, TextEditingController> _fieldControllers = {};

  bool get isNewRecord => widget.recordId == null;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType ?? RecordType.asset;

    if (!isNewRecord) {
      _loadRecord();
    } else {
      _initializeFieldControllers();
    }
  }

  void _initializeFieldControllers() {
    _fieldControllers.clear();
    for (final field in _getFieldsForType(_selectedType)) {
      _fieldControllers[field.key] = TextEditingController();
    }
  }

  Future<void> _loadRecord() async {
    setState(() => _isLoading = true);
    try {
      final record = await ref.read(recordByIdProvider(widget.recordId!).future);
      if (record != null && mounted) {
        setState(() {
          _labelController.text = record.label;
          _selectedType = record.recordType;
          _initializeFieldControllers();
          _populateFieldsFromRecord(record);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load record: $e')),
        );
      }
    }
  }

  void _populateFieldsFromRecord(RecordModel record) {
    record.data.when(
      asset: (type, institution, accountNumber, description, value, currency,
          location, notes, attachmentIds) {
        _setField('assetType', type);
        _setField('institution', institution);
        _setField('accountNumber', accountNumber);
        _setField('description', description);
        _setField('estimatedValue', value?.toString());
        _setField('location', location);
        _setField('notes', notes);
      },
      liability: (type, institution, accountNumber, originalAmount,
          currentBalance, interestRate, monthlyPayment, dueDate, currency,
          notes, attachmentIds) {
        _setField('liabilityType', type);
        _setField('institution', institution);
        _setField('accountNumber', accountNumber);
        _setField('originalAmount', originalAmount?.toString());
        _setField('currentBalance', currentBalance?.toString());
        _setField('interestRate', interestRate?.toString());
        _setField('notes', notes);
      },
      coverage: (type, provider, policyNumber, premium, premiumFrequency,
          effectiveDate, expirationDate, coverageAmount, deductible,
          beneficiary, agentName, agentPhone, notes, attachmentIds) {
        _setField('coverageType', type);
        _setField('provider', provider);
        _setField('policyNumber', policyNumber);
        _setField('premium', premium?.toString());
        _setField('coverageAmount', coverageAmount?.toString());
        _setField('beneficiary', beneficiary);
        _setField('agentName', agentName);
        _setField('agentPhone', agentPhone);
        _setField('notes', notes);
      },
      contact: (type, firstName, lastName, company, role, phone, email, address,
          relationship, birthday, notes, attachmentIds) {
        _setField('contactType', type);
        _setField('firstName', firstName);
        _setField('lastName', lastName);
        _setField('company', company);
        _setField('role', role);
        _setField('phone', phone);
        _setField('email', email);
        _setField('address', address);
        _setField('relationship', relationship);
        _setField('notes', notes);
      },
      medical: (type, name, description, provider, date, dosage, frequency,
          severity, notes, attachmentIds) {
        _setField('medicalType', type);
        _setField('name', name);
        _setField('description', description);
        _setField('provider', provider);
        _setField('dosage', dosage);
        _setField('frequency', frequency);
        _setField('severity', severity);
        _setField('notes', notes);
      },
      credential: (type, service, username, password, url, apiKey, secretKey,
          expirationDate, twoFactorMethod, recoveryInfo, notes, attachmentIds) {
        _setField('credentialType', type);
        _setField('service', service);
        _setField('username', username);
        _setField('password', password);
        _setField('url', url);
        _setField('notes', notes);
      },
      document: (type, issuer, documentNumber, issueDate, expirationDate,
          location, description, notes, attachmentIds) {
        _setField('documentType', type);
        _setField('issuer', issuer);
        _setField('documentNumber', documentNumber);
        _setField('location', location);
        _setField('description', description);
        _setField('notes', notes);
      },
      custom: (fields, notes, attachmentIds) {
        _setField('notes', notes);
      },
    );
  }

  void _setField(String key, String? value) {
    if (value != null && _fieldControllers.containsKey(key)) {
      _fieldControllers[key]!.text = value;
    }
  }

  String? _getField(String key) {
    final value = _fieldControllers[key]?.text.trim();
    return value?.isEmpty == true ? null : value;
  }

  double? _getDoubleField(String key) {
    final value = _getField(key);
    return value != null ? double.tryParse(value) : null;
  }

  @override
  void dispose() {
    _labelController.dispose();
    for (final controller in _fieldControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldDiscard = await _showDiscardDialog();
        if (shouldDiscard && context.mounted) {
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isNewRecord ? 'New ${_selectedType.singularName}' : 'Edit Record'),
          actions: [
            TextButton(
              onPressed: _isLoading ? null : _saveRecord,
              child: const Text('Save'),
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                onChanged: () {
                  if (!_hasChanges) setState(() => _hasChanges = true);
                },
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Type selector (only for new records)
                    if (isNewRecord) ...[
                      Text('Record Type', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: RecordType.values.map((type) {
                          return ChoiceChip(
                            label: Text(type.singularName),
                            selected: _selectedType == type,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() {
                                  _selectedType = type;
                                  _initializeFieldControllers();
                                });
                              }
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                    ],
                    // Label field
                    TextFormField(
                      controller: _labelController,
                      decoration: const InputDecoration(
                        labelText: 'Name / Label *',
                        hintText: 'Give this record a name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    // Type-specific fields
                    ..._buildFieldsForType(_selectedType),
                  ],
                ),
              ),
      ),
    );
  }

  List<Widget> _buildFieldsForType(RecordType type) {
    final fields = _getFieldsForType(type);
    return fields.map((field) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          controller: _fieldControllers[field.key],
          decoration: InputDecoration(
            labelText: field.label,
            hintText: field.hint,
            border: const OutlineInputBorder(),
          ),
          keyboardType: field.keyboardType,
          maxLines: field.maxLines,
          obscureText: field.isPassword,
        ),
      );
    }).toList();
  }

  List<_FieldConfig> _getFieldsForType(RecordType type) {
    switch (type) {
      case RecordType.asset:
        return [
          _FieldConfig('assetType', 'Asset Type', hint: 'e.g., Bank Account, Investment'),
          _FieldConfig('institution', 'Institution', hint: 'e.g., Chase, Fidelity'),
          _FieldConfig('accountNumber', 'Account Number'),
          _FieldConfig('estimatedValue', 'Estimated Value', keyboardType: TextInputType.number),
          _FieldConfig('location', 'Location', hint: 'Where is this located?'),
          _FieldConfig('description', 'Description', maxLines: 2),
          _FieldConfig('notes', 'Notes', maxLines: 3),
        ];
      case RecordType.liability:
        return [
          _FieldConfig('liabilityType', 'Liability Type', hint: 'e.g., Mortgage, Loan'),
          _FieldConfig('institution', 'Institution'),
          _FieldConfig('accountNumber', 'Account Number'),
          _FieldConfig('originalAmount', 'Original Amount', keyboardType: TextInputType.number),
          _FieldConfig('currentBalance', 'Current Balance', keyboardType: TextInputType.number),
          _FieldConfig('interestRate', 'Interest Rate (%)', keyboardType: TextInputType.number),
          _FieldConfig('notes', 'Notes', maxLines: 3),
        ];
      case RecordType.coverage:
        return [
          _FieldConfig('coverageType', 'Coverage Type', hint: 'e.g., Health, Auto, Home'),
          _FieldConfig('provider', 'Provider'),
          _FieldConfig('policyNumber', 'Policy Number'),
          _FieldConfig('premium', 'Premium', keyboardType: TextInputType.number),
          _FieldConfig('coverageAmount', 'Coverage Amount', keyboardType: TextInputType.number),
          _FieldConfig('beneficiary', 'Beneficiary'),
          _FieldConfig('agentName', 'Agent Name'),
          _FieldConfig('agentPhone', 'Agent Phone', keyboardType: TextInputType.phone),
          _FieldConfig('notes', 'Notes', maxLines: 3),
        ];
      case RecordType.contact:
        return [
          _FieldConfig('contactType', 'Contact Type', hint: 'e.g., Family, Professional'),
          _FieldConfig('firstName', 'First Name'),
          _FieldConfig('lastName', 'Last Name'),
          _FieldConfig('company', 'Company'),
          _FieldConfig('role', 'Role / Title'),
          _FieldConfig('phone', 'Phone', keyboardType: TextInputType.phone),
          _FieldConfig('email', 'Email', keyboardType: TextInputType.emailAddress),
          _FieldConfig('address', 'Address', maxLines: 2),
          _FieldConfig('relationship', 'Relationship'),
          _FieldConfig('notes', 'Notes', maxLines: 3),
        ];
      case RecordType.medical:
        return [
          _FieldConfig('medicalType', 'Type', hint: 'e.g., Condition, Medication, Allergy'),
          _FieldConfig('name', 'Name'),
          _FieldConfig('provider', 'Provider / Doctor'),
          _FieldConfig('dosage', 'Dosage'),
          _FieldConfig('frequency', 'Frequency'),
          _FieldConfig('severity', 'Severity'),
          _FieldConfig('description', 'Description', maxLines: 2),
          _FieldConfig('notes', 'Notes', maxLines: 3),
        ];
      case RecordType.credential:
        return [
          _FieldConfig('credentialType', 'Credential Type', hint: 'e.g., Login, API Key'),
          _FieldConfig('service', 'Service / Website'),
          _FieldConfig('username', 'Username'),
          _FieldConfig('password', 'Password', isPassword: true),
          _FieldConfig('url', 'URL', keyboardType: TextInputType.url),
          _FieldConfig('notes', 'Notes', maxLines: 3),
        ];
      case RecordType.document:
        return [
          _FieldConfig('documentType', 'Document Type', hint: 'e.g., Will, Deed, Title'),
          _FieldConfig('issuer', 'Issuer'),
          _FieldConfig('documentNumber', 'Document Number'),
          _FieldConfig('location', 'Physical Location', hint: 'Where is this stored?'),
          _FieldConfig('description', 'Description', maxLines: 2),
          _FieldConfig('notes', 'Notes', maxLines: 3),
        ];
      case RecordType.custom:
        return [
          _FieldConfig('notes', 'Notes', maxLines: 5),
        ];
    }
  }

  RecordData _buildRecordData() {
    switch (_selectedType) {
      case RecordType.asset:
        return RecordData.asset(
          assetType: _getField('assetType'),
          institution: _getField('institution'),
          accountNumber: _getField('accountNumber'),
          estimatedValue: _getDoubleField('estimatedValue'),
          location: _getField('location'),
          description: _getField('description'),
          notes: _getField('notes'),
        );
      case RecordType.liability:
        return RecordData.liability(
          liabilityType: _getField('liabilityType'),
          institution: _getField('institution'),
          accountNumber: _getField('accountNumber'),
          originalAmount: _getDoubleField('originalAmount'),
          currentBalance: _getDoubleField('currentBalance'),
          interestRate: _getDoubleField('interestRate'),
          notes: _getField('notes'),
        );
      case RecordType.coverage:
        return RecordData.coverage(
          coverageType: _getField('coverageType'),
          provider: _getField('provider'),
          policyNumber: _getField('policyNumber'),
          premium: _getDoubleField('premium'),
          coverageAmount: _getDoubleField('coverageAmount'),
          beneficiary: _getField('beneficiary'),
          agentName: _getField('agentName'),
          agentPhone: _getField('agentPhone'),
          notes: _getField('notes'),
        );
      case RecordType.contact:
        return RecordData.contact(
          contactType: _getField('contactType'),
          firstName: _getField('firstName'),
          lastName: _getField('lastName'),
          company: _getField('company'),
          role: _getField('role'),
          phone: _getField('phone'),
          email: _getField('email'),
          address: _getField('address'),
          relationship: _getField('relationship'),
          notes: _getField('notes'),
        );
      case RecordType.medical:
        return RecordData.medical(
          medicalType: _getField('medicalType'),
          name: _getField('name'),
          provider: _getField('provider'),
          dosage: _getField('dosage'),
          frequency: _getField('frequency'),
          severity: _getField('severity'),
          description: _getField('description'),
          notes: _getField('notes'),
        );
      case RecordType.credential:
        return RecordData.credential(
          credentialType: _getField('credentialType'),
          service: _getField('service'),
          username: _getField('username'),
          password: _getField('password'),
          url: _getField('url'),
          notes: _getField('notes'),
        );
      case RecordType.document:
        return RecordData.document(
          documentType: _getField('documentType'),
          issuer: _getField('issuer'),
          documentNumber: _getField('documentNumber'),
          location: _getField('location'),
          description: _getField('description'),
          notes: _getField('notes'),
        );
      case RecordType.custom:
        return RecordData.custom(
          notes: _getField('notes'),
        );
    }
  }

  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final label = _labelController.text.trim();
      final data = _buildRecordData();

      if (isNewRecord) {
        await ref.read(recordNotifierProvider.notifier).createRecord(
          CreateRecordInput(
            label: label,
            recordType: _selectedType,
            data: data,
          ),
        );
      } else {
        await ref.read(recordNotifierProvider.notifier).updateRecord(
          widget.recordId!,
          UpdateRecordInput(
            label: label,
            data: data,
          ),
        );
      }

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    }
  }

  Future<bool> _showDiscardDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text('You have unsaved changes. Discard them?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Discard'),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _FieldConfig {
  final String key;
  final String label;
  final String? hint;
  final TextInputType keyboardType;
  final int maxLines;
  final bool isPassword;

  const _FieldConfig(
    this.key,
    this.label, {
    this.hint,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.isPassword = false,
  });
}
