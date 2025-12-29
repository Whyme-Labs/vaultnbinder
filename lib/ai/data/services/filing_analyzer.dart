import 'dart:convert';

import '../../../features/binder/domain/entities/record_entity.dart';
import '../../../features/cards/domain/entities/card_entity.dart';
import '../../../features/filing_tray/domain/entities/filing_suggestion_entity.dart';
import '../../domain/entities/ai_entities.dart';
import 'gemma_service.dart';

/// Service for analyzing cards and generating filing suggestions.
class FilingAnalyzer {
  final GemmaService _gemmaService;

  FilingAnalyzer({required GemmaService gemmaService})
      : _gemmaService = gemmaService;

  /// Whether the analyzer is ready.
  bool get isReady => _gemmaService.isReady;

  /// Analyze a card and generate a filing suggestion.
  Future<FilingAnalysisResult?> analyzeCard(CardModel card) async {
    if (!isReady) {
      return null;
    }

    try {
      final prompt = _buildAnalysisPrompt(card);
      final response = await _gemmaService.generate(prompt);
      return _parseResponse(response);
    } catch (e) {
      // Return null on failure - don't crash the app
      return null;
    }
  }

  /// Analyze multiple cards in batch.
  Future<List<FilingAnalysisResult?>> analyzeCards(List<CardModel> cards) async {
    final results = <FilingAnalysisResult?>[];

    for (final card in cards) {
      final result = await analyzeCard(card);
      results.add(result);
    }

    return results;
  }

  /// Convert an analysis result to a filing suggestion.
  FilingSuggestionModel? createSuggestion({
    required String cardId,
    required FilingAnalysisResult analysis,
  }) {
    final recordType = _parseRecordType(analysis.recordType);
    if (recordType == null) return null;

    return FilingSuggestionModel(
      id: 'suggestion_${DateTime.now().millisecondsSinceEpoch}',
      cardId: cardId,
      suggestedRecordType: recordType,
      suggestedFields: SuggestedFields(fields: analysis.suggestedFields),
      confidence: analysis.confidence,
      evidence: analysis.evidence,
      status: FilingSuggestionStatus.pending,
      createdAt: DateTime.now(),
    );
  }

  /// Build the prompt for card analysis.
  String _buildAnalysisPrompt(CardModel card) {
    return '''You are a personal document filing assistant. Analyze the following note and determine how it should be filed.

Available record types:
- asset: Bank accounts, investments, property, vehicles, valuables
- liability: Loans, mortgages, credit cards, debts
- coverage: Insurance policies (health, life, auto, home)
- contact: People, professionals, emergency contacts
- medical: Health conditions, medications, allergies, procedures
- credential: Logins, passwords, API keys, certificates
- document: Legal documents, contracts, certificates, IDs
- custom: Anything that doesn't fit the above categories

Note content:
"""
${card.content}
"""

Analyze this note and respond with ONLY a JSON object (no other text) in this exact format:
{
  "record_type": "<one of: asset, liability, coverage, contact, medical, credential, document, custom>",
  "confidence": <number between 0.0 and 1.0>,
  "suggested_fields": {
    "<field_name>": "<extracted_value>",
    ...
  },
  "evidence": "<brief explanation of why you chose this record type>",
  "detected_entities": ["<entity1>", "<entity2>", ...]
}

JSON response:''';
  }

  /// Parse the AI response into a structured result.
  FilingAnalysisResult? _parseResponse(String response) {
    try {
      // Extract JSON from response (in case there's extra text)
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(response);
      if (jsonMatch == null) return null;

      final jsonStr = jsonMatch.group(0)!;
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;

      // Normalize field names (handle snake_case from AI)
      final recordType = json['record_type'] as String? ??
                         json['recordType'] as String? ??
                         'custom';

      final confidence = (json['confidence'] as num?)?.toDouble() ?? 0.5;

      final suggestedFields = json['suggested_fields'] as Map<String, dynamic>? ??
                              json['suggestedFields'] as Map<String, dynamic>? ??
                              <String, dynamic>{};

      final evidence = json['evidence'] as String?;

      final detectedEntities = (json['detected_entities'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          (json['detectedEntities'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          <String>[];

      return FilingAnalysisResult(
        recordType: recordType,
        confidence: confidence.clamp(0.0, 1.0),
        suggestedFields: suggestedFields,
        evidence: evidence,
        detectedEntities: detectedEntities,
      );
    } catch (e) {
      return null;
    }
  }

  /// Parse a record type string to enum.
  RecordType? _parseRecordType(String typeStr) {
    final normalized = typeStr.toLowerCase().trim();

    switch (normalized) {
      case 'asset':
        return RecordType.asset;
      case 'liability':
        return RecordType.liability;
      case 'coverage':
        return RecordType.coverage;
      case 'contact':
        return RecordType.contact;
      case 'medical':
        return RecordType.medical;
      case 'credential':
        return RecordType.credential;
      case 'document':
        return RecordType.document;
      case 'custom':
        return RecordType.custom;
      default:
        return null;
    }
  }

  /// Get a simple category suggestion without full AI analysis.
  /// Uses keyword matching as a fallback when AI is not available.
  RecordType suggestCategoryByKeywords(String content) {
    final lower = content.toLowerCase();

    // Asset keywords
    if (_containsAny(lower, [
      'bank', 'account', 'savings', 'checking', 'investment',
      'stock', 'bond', 'property', 'house', 'car', 'vehicle',
      'asset', 'portfolio', 'retirement', '401k', 'ira'
    ])) {
      return RecordType.asset;
    }

    // Liability keywords
    if (_containsAny(lower, [
      'loan', 'mortgage', 'debt', 'credit card', 'owe',
      'payment', 'interest rate', 'balance due', 'liability'
    ])) {
      return RecordType.liability;
    }

    // Coverage keywords
    if (_containsAny(lower, [
      'insurance', 'policy', 'coverage', 'premium', 'deductible',
      'claim', 'beneficiary', 'health insurance', 'life insurance',
      'auto insurance', 'home insurance'
    ])) {
      return RecordType.coverage;
    }

    // Contact keywords
    if (_containsAny(lower, [
      'phone', 'email', 'address', 'contact', 'name:',
      'dr.', 'doctor', 'lawyer', 'attorney', 'accountant',
      'emergency contact', 'call', 'reach'
    ])) {
      return RecordType.contact;
    }

    // Medical keywords
    if (_containsAny(lower, [
      'doctor', 'medical', 'health', 'prescription', 'medication',
      'allergy', 'diagnosis', 'treatment', 'hospital', 'pharmacy',
      'blood type', 'condition', 'surgery'
    ])) {
      return RecordType.medical;
    }

    // Credential keywords
    if (_containsAny(lower, [
      'password', 'login', 'username', 'api key', 'secret',
      'credential', 'authentication', 'token', 'certificate',
      'key', 'pin', 'security code'
    ])) {
      return RecordType.credential;
    }

    // Document keywords
    if (_containsAny(lower, [
      'document', 'contract', 'agreement', 'will', 'deed',
      'title', 'certificate', 'license', 'passport', 'id',
      'birth certificate', 'social security'
    ])) {
      return RecordType.document;
    }

    // Default to custom
    return RecordType.custom;
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((kw) => text.contains(kw));
  }
}
