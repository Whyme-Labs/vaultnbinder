import 'package:freezed_annotation/freezed_annotation.dart';

part 'record_entity.freezed.dart';
part 'record_entity.g.dart';

/// Record types supported in the Binder.
enum RecordType {
  asset,
  liability,
  coverage,
  contact,
  medical,
  credential,
  document,
  custom,
}

/// Extension to provide display names and icons for record types.
extension RecordTypeExtension on RecordType {
  String get displayName {
    switch (this) {
      case RecordType.asset:
        return 'Assets';
      case RecordType.liability:
        return 'Liabilities';
      case RecordType.coverage:
        return 'Coverage';
      case RecordType.contact:
        return 'Contacts';
      case RecordType.medical:
        return 'Medical';
      case RecordType.credential:
        return 'Credentials';
      case RecordType.document:
        return 'Documents';
      case RecordType.custom:
        return 'Custom';
    }
  }

  String get singularName {
    switch (this) {
      case RecordType.asset:
        return 'Asset';
      case RecordType.liability:
        return 'Liability';
      case RecordType.coverage:
        return 'Coverage';
      case RecordType.contact:
        return 'Contact';
      case RecordType.medical:
        return 'Medical Record';
      case RecordType.credential:
        return 'Credential';
      case RecordType.document:
        return 'Document';
      case RecordType.custom:
        return 'Custom';
    }
  }

  String get pluralName {
    switch (this) {
      case RecordType.asset:
        return 'Assets';
      case RecordType.liability:
        return 'Liabilities';
      case RecordType.coverage:
        return 'Coverages';
      case RecordType.contact:
        return 'Contacts';
      case RecordType.medical:
        return 'Medical Records';
      case RecordType.credential:
        return 'Credentials';
      case RecordType.document:
        return 'Documents';
      case RecordType.custom:
        return 'Custom';
    }
  }
}

/// A decrypted record entity for use in the UI.
@freezed
sealed class RecordModel with _$RecordModel {
  const factory RecordModel({
    required String id,
    required String label,
    required RecordType recordType,
    required RecordData data,
    String? parentId,
    @Default(0) int sortOrder,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(false) bool isDeleted,
  }) = _RecordModel;

  const RecordModel._();

  /// Check if this record has a parent.
  bool get hasParent => parentId != null;
}

/// Input for creating a new record.
@freezed
sealed class CreateRecordInput with _$CreateRecordInput {
  const factory CreateRecordInput({
    required String label,
    required RecordType recordType,
    required RecordData data,
    String? parentId,
  }) = _CreateRecordInput;
}

/// Input for updating a record.
@freezed
sealed class UpdateRecordInput with _$UpdateRecordInput {
  const factory UpdateRecordInput({
    String? label,
    RecordData? data,
    String? parentId,
    int? sortOrder,
  }) = _UpdateRecordInput;
}

/// Base sealed class for type-specific record data.
@Freezed(unionKey: 'type')
sealed class RecordData with _$RecordData {
  /// Asset record (bank accounts, investments, property, vehicles, etc.)
  const factory RecordData.asset({
    String? assetType, // bank_account, investment, property, vehicle, other
    String? institution,
    String? accountNumber,
    String? description,
    double? estimatedValue,
    String? currency,
    String? location,
    String? notes,
    @Default([]) List<String> attachmentIds,
  }) = AssetData;

  /// Liability record (loans, mortgages, credit cards, etc.)
  const factory RecordData.liability({
    String? liabilityType, // mortgage, loan, credit_card, other
    String? institution,
    String? accountNumber,
    double? originalAmount,
    double? currentBalance,
    double? interestRate,
    double? monthlyPayment,
    DateTime? dueDate,
    String? currency,
    String? notes,
    @Default([]) List<String> attachmentIds,
  }) = LiabilityData;

  /// Coverage record (insurance policies)
  const factory RecordData.coverage({
    String? coverageType, // health, life, auto, home, umbrella, other
    String? provider,
    String? policyNumber,
    double? premium,
    String? premiumFrequency, // monthly, quarterly, annual
    DateTime? effectiveDate,
    DateTime? expirationDate,
    double? coverageAmount,
    double? deductible,
    String? beneficiary,
    String? agentName,
    String? agentPhone,
    String? notes,
    @Default([]) List<String> attachmentIds,
  }) = CoverageData;

  /// Contact record (people, professionals, etc.)
  const factory RecordData.contact({
    String? contactType, // family, friend, professional, emergency, other
    String? firstName,
    String? lastName,
    String? company,
    String? role,
    String? phone,
    String? email,
    String? address,
    String? relationship,
    DateTime? birthday,
    String? notes,
    @Default([]) List<String> attachmentIds,
  }) = ContactData;

  /// Medical record (health information)
  const factory RecordData.medical({
    String? medicalType, // condition, medication, allergy, procedure, provider
    String? name,
    String? description,
    String? provider,
    DateTime? date,
    String? dosage,
    String? frequency,
    String? severity, // mild, moderate, severe
    String? notes,
    @Default([]) List<String> attachmentIds,
  }) = MedicalData;

  /// Credential record (logins, keys, etc.)
  const factory RecordData.credential({
    String? credentialType, // login, api_key, certificate, physical_key, other
    String? service,
    String? username,
    String? password,
    String? url,
    String? apiKey,
    String? secretKey,
    DateTime? expirationDate,
    String? twoFactorMethod,
    String? recoveryInfo,
    String? notes,
    @Default([]) List<String> attachmentIds,
  }) = CredentialData;

  /// Document record (important documents)
  const factory RecordData.document({
    String? documentType, // will, deed, title, certificate, contract, other
    String? issuer,
    String? documentNumber,
    DateTime? issueDate,
    DateTime? expirationDate,
    String? location, // where the physical document is stored
    String? description,
    String? notes,
    @Default([]) List<String> attachmentIds,
  }) = DocumentData;

  /// Custom record (user-defined)
  const factory RecordData.custom({
    @Default({}) Map<String, dynamic> fields,
    String? notes,
    @Default([]) List<String> attachmentIds,
  }) = CustomData;

  factory RecordData.fromJson(Map<String, dynamic> json) =>
      _$RecordDataFromJson(json);
}

/// Card-Record link model.
@freezed
sealed class CardRecordLinkModel with _$CardRecordLinkModel {
  const factory CardRecordLinkModel({
    required String id,
    required String cardId,
    required String recordId,
    String? fieldMapping, // Which field in the record the card maps to
    required DateTime createdAt,
  }) = _CardRecordLinkModel;
}
