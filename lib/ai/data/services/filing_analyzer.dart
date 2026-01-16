import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../features/binder/domain/entities/record_entity.dart';
import '../../../features/cards/domain/entities/card_entity.dart';
import '../../../features/filing_tray/domain/entities/filing_suggestion_entity.dart';
import '../../domain/entities/ai_entities.dart';
import 'gemma_service.dart';

/// Service for analyzing cards and generating filing suggestions using FunctionGemma.
class FilingAnalyzer {
  final GemmaService _gemmaService;

  FilingAnalyzer({required GemmaService gemmaService})
      : _gemmaService = gemmaService;

  /// Whether the analyzer is ready.
  bool get isReady => _gemmaService.isReady;

  /// Analyze a card and generate a filing suggestion using the AI model.
  Future<FilingAnalysisResult?> analyzeCard(CardModel card) async {
    if (!isReady) {
      return null;
    }

    try {
      final prompt = _buildFunctionPrompt(card);
      debugPrint('FilingAnalyzer: Sending prompt:\n$prompt');

      final response = await _gemmaService.generate(prompt);
      debugPrint('FilingAnalyzer: Got response:\n$response');

      // Parse JSON response
      final result = _parseResponse(response);
      debugPrint('FilingAnalyzer: Parsed result: ${result?.recordType ?? "null"}');
      return result;
    } catch (e) {
      debugPrint('FilingAnalyzer: Error analyzing card: $e');
      // Return null on failure - don't crash the app
      return null;
    }
  }

  /// Map filing category to record type.
  String _mapCategoryToRecordType(String category, String recordType) {
    // If recordType is already a valid record type, use it
    final validTypes = ['asset', 'liability', 'coverage', 'contact', 'medical', 'credential', 'document', 'custom'];
    if (validTypes.contains(recordType.toLowerCase())) {
      return recordType.toLowerCase();
    }

    // Map category to record type
    switch (category.toLowerCase()) {
      case 'financial':
        return 'asset';
      case 'health':
        return 'medical';
      case 'legal':
        return 'document';
      case 'personal':
        return 'contact';
      case 'work':
        return 'document';
      case 'education':
        return 'document';
      case 'travel':
        return 'document';
      case 'home':
        return 'asset';
      default:
        return 'custom';
    }
  }

  /// Build a simple, short prompt for filing analysis.
  ///
  /// Uses direct JSON output format - keeps prompt short to avoid truncation.
  String _buildFunctionPrompt(CardModel card) {
    // Truncate very long content to avoid token limits
    var content = card.content;
    if (content.length > 500) {
      content = '${content.substring(0, 500)}...';
    }

    return '''Categorize this note. Reply with JSON only.

Note: "$content"

{"type":"note/document/receipt/other","category":"personal/work/financial/health/other","title":"short title","confidence":0.8}''';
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

  /// Parse the AI response into a structured result.
  ///
  /// Handles the simplified JSON format:
  /// {"type":"note/document/receipt/other","category":"personal/work/financial/health/other","title":"short title","confidence":0.8}
  FilingAnalysisResult? _parseResponse(String response) {
    try {
      // Extract JSON from response (in case there's extra text)
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(response);
      if (jsonMatch == null) return null;

      final jsonStr = jsonMatch.group(0)!;
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;

      // Get category and type from simplified format
      final category = json['category'] as String? ?? 'personal';
      final type = json['type'] as String? ?? 'note';
      final title = json['title'] as String?;

      // Map category to record type
      final recordType = _mapCategoryToRecordType(category, type);

      final confidence = (json['confidence'] as num?)?.toDouble() ?? 0.5;

      // Build suggested fields from available data
      final suggestedFields = <String, dynamic>{};
      if (title != null && title.isNotEmpty) {
        suggestedFields['title'] = title;
      }
      suggestedFields['type'] = type;
      suggestedFields['category'] = category;

      return FilingAnalysisResult(
        recordType: recordType,
        confidence: confidence.clamp(0.0, 1.0),
        suggestedFields: suggestedFields,
        evidence: 'Type: $type, Category: $category',
        detectedEntities: <String>[],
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
