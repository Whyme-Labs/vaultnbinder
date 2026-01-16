/// Function definitions for FunctionGemma.
///
/// These define the structured outputs that FunctionGemma can generate
/// for VaultNBinder's AI operations.
library;

import 'dart:convert' show JsonDecoder;

/// All available function definitions for the app.
class AIFunctionDefinitions {
  AIFunctionDefinitions._();

  /// Suggest a filing category for unfiled cards.
  static const suggestFilingCategory = '''
{
  "name": "suggest_filing_category",
  "description": "Analyzes card content and suggests the most appropriate filing category",
  "parameters": {
    "type": "object",
    "properties": {
      "category": {
        "type": "string",
        "enum": ["financial", "health", "legal", "personal", "work", "education", "travel", "home", "other"],
        "description": "The suggested filing category"
      },
      "confidence": {
        "type": "number",
        "description": "Confidence score between 0 and 1"
      },
      "reasoning": {
        "type": "string",
        "description": "Brief explanation for the category suggestion"
      },
      "subcategory": {
        "type": "string",
        "description": "Optional more specific subcategory"
      }
    },
    "required": ["category", "confidence"]
  }
}''';

  /// Extract tags from content.
  static const extractTags = '''
{
  "name": "extract_tags",
  "description": "Extracts relevant tags from the given content",
  "parameters": {
    "type": "object",
    "properties": {
      "tags": {
        "type": "array",
        "items": {"type": "string"},
        "description": "List of relevant tags (max 5)"
      },
      "entities": {
        "type": "array",
        "items": {"type": "string"},
        "description": "Named entities found (people, places, organizations)"
      },
      "topics": {
        "type": "array",
        "items": {"type": "string"},
        "description": "Main topics discussed"
      }
    },
    "required": ["tags"]
  }
}''';

  /// Categorize a life log entry.
  static const categorizeLifeLog = '''
{
  "name": "categorize_life_log",
  "description": "Categorizes a life log entry and suggests metadata",
  "parameters": {
    "type": "object",
    "properties": {
      "category": {
        "type": "string",
        "enum": ["daily", "milestone", "memory", "reflection", "goal", "achievement", "experience"],
        "description": "The life log category"
      },
      "mood": {
        "type": "string",
        "enum": ["joyful", "content", "neutral", "thoughtful", "challenging"],
        "description": "The mood of the entry"
      },
      "suggestedTitle": {
        "type": "string",
        "description": "A suggested title for the entry (max 50 chars)"
      },
      "suggestedTags": {
        "type": "array",
        "items": {"type": "string"},
        "description": "Suggested tags for the entry (max 3)"
      }
    },
    "required": ["category", "mood"]
  }
}''';

  /// Summarize card content.
  static const summarizeCard = '''
{
  "name": "summarize_card",
  "description": "Creates a concise summary of card content",
  "parameters": {
    "type": "object",
    "properties": {
      "summary": {
        "type": "string",
        "description": "A concise summary (max 100 chars)"
      },
      "keyPoints": {
        "type": "array",
        "items": {"type": "string"},
        "description": "Key points from the content (max 3)"
      },
      "actionItems": {
        "type": "array",
        "items": {"type": "string"},
        "description": "Any action items identified"
      }
    },
    "required": ["summary"]
  }
}''';

  /// Analyze filing - comprehensive analysis for filing tray.
  static const analyzeForFiling = '''
{
  "name": "analyze_for_filing",
  "description": "Comprehensive analysis of content for filing into the binder",
  "parameters": {
    "type": "object",
    "properties": {
      "recordType": {
        "type": "string",
        "enum": ["receipt", "invoice", "contract", "certificate", "letter", "note", "photo", "document", "other"],
        "description": "The type of record/document"
      },
      "filingCategory": {
        "type": "string",
        "enum": ["financial", "health", "legal", "personal", "work", "education", "travel", "home", "other"],
        "description": "Suggested filing category"
      },
      "suggestedFields": {
        "type": "object",
        "properties": {
          "title": {"type": "string"},
          "date": {"type": "string"},
          "amount": {"type": "string"},
          "vendor": {"type": "string"},
          "description": {"type": "string"}
        },
        "description": "Suggested field values for the record"
      },
      "confidence": {
        "type": "number",
        "description": "Overall confidence score 0-1"
      },
      "detectedEntities": {
        "type": "array",
        "items": {"type": "string"},
        "description": "Named entities found in the content"
      }
    },
    "required": ["recordType", "filingCategory", "confidence"]
  }
}''';

  /// All function definitions as a list.
  static const List<String> all = [
    suggestFilingCategory,
    extractTags,
    categorizeLifeLog,
    summarizeCard,
    analyzeForFiling,
  ];

  /// Get function definition by name.
  static String? getByName(String name) {
    switch (name) {
      case 'suggest_filing_category':
        return suggestFilingCategory;
      case 'extract_tags':
        return extractTags;
      case 'categorize_life_log':
        return categorizeLifeLog;
      case 'summarize_card':
        return summarizeCard;
      case 'analyze_for_filing':
        return analyzeForFiling;
      default:
        return null;
    }
  }
}

/// Function call result from FunctionGemma.
class FunctionCallResult {
  final String functionName;
  final Map<String, dynamic> arguments;
  final bool success;
  final String? error;

  const FunctionCallResult({
    required this.functionName,
    required this.arguments,
    this.success = true,
    this.error,
  });

  factory FunctionCallResult.fromResponse(String response) {
    try {
      // Parse the function call from the model response
      // FunctionGemma outputs in a specific format
      final functionMatch = RegExp(r'<function_call>\s*(\{.*?\})\s*</function_call>', dotAll: true)
          .firstMatch(response);

      if (functionMatch != null) {
        final jsonStr = functionMatch.group(1)!;
        final json = _parseJson(jsonStr);
        return FunctionCallResult(
          functionName: json['name'] as String? ?? 'unknown',
          arguments: json['arguments'] as Map<String, dynamic>? ?? {},
        );
      }

      // Try parsing as direct JSON
      final json = _parseJson(response);
      if (json.containsKey('name') && json.containsKey('arguments')) {
        return FunctionCallResult(
          functionName: json['name'] as String,
          arguments: json['arguments'] as Map<String, dynamic>,
        );
      }

      // If no function call format, try to extract structured data directly
      return FunctionCallResult(
        functionName: 'direct_response',
        arguments: json,
      );
    } catch (e) {
      return FunctionCallResult(
        functionName: 'error',
        arguments: {'raw_response': response},
        success: false,
        error: 'Failed to parse function call: $e',
      );
    }
  }

  static Map<String, dynamic> _parseJson(String jsonStr) {
    // Clean up the JSON string
    final cleaned = jsonStr
        .replaceAll(RegExp(r'[\r\n]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Simple JSON parsing - in production use dart:convert
    // This is a placeholder for proper JSON parsing
    try {
      return Map<String, dynamic>.from(
        (const JsonDecoder().convert(cleaned) as Map),
      );
    } catch (e) {
      throw FormatException('Invalid JSON: $cleaned');
    }
  }

  T? getArgument<T>(String key) {
    return arguments[key] as T?;
  }

  List<String> getStringList(String key) {
    final value = arguments[key];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return [];
  }
}
