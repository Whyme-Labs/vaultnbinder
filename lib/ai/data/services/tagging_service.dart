import 'dart:convert';

import '../../../features/cards/domain/entities/card_entity.dart';
import 'gemma_service.dart';

/// Service for AI-powered smart tagging using FunctionGemma.
class TaggingService {
  final GemmaService _gemmaService;

  TaggingService({required GemmaService gemmaService})
      : _gemmaService = gemmaService;

  /// Whether the service is ready.
  bool get isReady => _gemmaService.isReady;

  /// Suggest tags for content using FunctionGemma.
  ///
  /// Returns a list of 3-5 relevant lowercase tags.
  Future<List<String>> suggestTags(String content) async {
    if (!isReady || content.trim().isEmpty) {
      return [];
    }

    // Skip if content is too short
    if (content.length < 20) {
      return [];
    }

    // Simple JSON prompt for tag extraction
    final prompt = '''Extract 3-5 relevant tags from this content. Respond ONLY with a JSON array of lowercase tags, no other text.

Content:
"${_truncateContent(content)}"

Tags (JSON array):''';

    try {
      final response = await _gemmaService.generate(prompt);
      return _parseTags(response);
    } catch (e) {
      return [];
    }
  }

  /// Suggest a life log category for content using FunctionGemma.
  Future<LifeLogCategory?> suggestCategory(String content) async {
    if (!isReady || content.trim().isEmpty) {
      return null;
    }

    // Simple prompt for category suggestion
    final prompt = '''Categorize this life log entry. Respond with ONLY one word from: daily, milestone, memory, reflection, goal, achievement, experience

Entry:
"${_truncateContent(content)}"

Category:''';

    try {
      final response = await _gemmaService.generate(prompt);
      return _parseCategory(response.trim().toLowerCase());
    } catch (e) {
      return null;
    }
  }

  /// Suggest a title for content.
  Future<String?> suggestTitle(String content) async {
    if (!isReady || content.trim().isEmpty) {
      return null;
    }

    // Skip if content is too short
    if (content.length < 30) {
      return null;
    }

    final prompt = '''Create a brief, descriptive title (3-7 words) for this content.
Return ONLY the title, nothing else. No quotes, no punctuation at the end.

Content:
"""
${_truncateContent(content)}
"""

Title:''';

    try {
      final response = await _gemmaService.generate(prompt);
      final title = response.trim();
      // Remove quotes if present
      var cleaned = title;
      if (cleaned.startsWith('"') || cleaned.startsWith("'")) {
        cleaned = cleaned.substring(1);
      }
      if (cleaned.endsWith('"') || cleaned.endsWith("'")) {
        cleaned = cleaned.substring(0, cleaned.length - 1);
      }
      cleaned = cleaned.trim();
      // Validate length
      if (cleaned.length < 3 || cleaned.length > 100) {
        return null;
      }
      return cleaned;
    } catch (e) {
      return null;
    }
  }

  /// Parse tags from AI response.
  List<String> _parseTags(String response) {
    try {
      // Try to find JSON array in response
      final jsonMatch = RegExp(r'\[[\s\S]*?\]').firstMatch(response);
      if (jsonMatch != null) {
        final jsonStr = jsonMatch.group(0)!;
        final list = jsonDecode(jsonStr) as List<dynamic>;
        return list
            .map((e) => e.toString().toLowerCase().trim())
            .where((s) => s.isNotEmpty && s.length <= 30)
            .take(5)
            .toList();
      }

      // Fallback: try to parse comma-separated tags
      return response
          .split(RegExp(r'[,\n]'))
          .map((s) => s.toLowerCase().trim())
          .where((s) =>
              s.isNotEmpty &&
              s.length <= 30 &&
              !s.startsWith('[') &&
              !s.endsWith(']'))
          .take(5)
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Parse category from AI response.
  /// Maps FunctionGemma categories to LifeLogCategory enum.
  LifeLogCategory? _parseCategory(String response) {
    final normalized = response
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z]'), '');

    switch (normalized) {
      // Direct mappings
      case 'diary':
      case 'daily':
      case 'reflection':
        return LifeLogCategory.diary;
      case 'event':
      case 'experience':
        return LifeLogCategory.event;
      case 'milestone':
      case 'achievement':
      case 'goal':
        return LifeLogCategory.milestone;
      case 'memory':
        return LifeLogCategory.memory;
      default:
        return null;
    }
  }

  /// Truncate content to avoid token limits.
  String _truncateContent(String content, {int maxLength = 1000}) {
    if (content.length <= maxLength) {
      return content;
    }
    return '${content.substring(0, maxLength)}...';
  }
}
