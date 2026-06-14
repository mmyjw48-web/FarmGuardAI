import 'dart:convert';
import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../features/livestock/models/livestock_model.dart';

/// Central service for all Gemini AI interactions.
class GeminiService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  static final GenerativeModel _model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: _apiKey,
    generationConfig: GenerationConfig(
      temperature: 0.2,
      maxOutputTokens: 2048,
    ),
  );

  // ── Livestock Disease Diagnosis ────────────────────────────────────
  static Future<Map<String, dynamic>> diagnoseLivestock(
      LivestockInput input) async {
    final prompt = _buildLivestockPrompt(input);
    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      return _parseLivestockResponse(text);
    } catch (e) {
      throw Exception('AI diagnosis failed: $e');
    }
  }

  // ── Plant Disease Detection (Image) ───────────────────────────────
  /// Sends an image file to Gemini Vision and returns structured disease info.
  static Future<Map<String, dynamic>> detectPlantDisease(
      String imagePath) async {
    try {
      final imageFile = File(imagePath);
      final imageBytes = await imageFile.readAsBytes();
      final ext = imagePath.split('.').last.toLowerCase();
      final mimeType = ext == 'png' ? 'image/png' : 'image/jpeg';

      final prompt = _buildPlantDiseasePrompt();

      final response = await _model.generateContent([
        Content.multi([
          DataPart(mimeType, imageBytes),
          TextPart(prompt),
        ])
      ]);

      final text = response.text ?? '';
      return _parsePlantDiseaseResponse(text);
    } catch (e) {
      throw Exception('Plant disease detection failed: $e');
    }
  }

  // ── AI Chat ────────────────────────────────────────────────────────
  static Future<String> chat({
    required String userMessage,
    required List<Map<String, String>> history,
  }) async {
    final contents = <Content>[];
    contents.add(Content.text(_chatSystemPrompt()));
    for (final msg in history) {
      if (msg['role'] == 'user') {
        contents.add(Content.text(msg['content'] ?? ''));
      } else {
        contents.add(Content.model([TextPart(msg['content'] ?? '')]));
      }
    }
    contents.add(Content.text(userMessage));

    int retries = 3;
    for (int attempt = 0; attempt < retries; attempt++) {
      try {
        final response = await _model.generateContent(contents);
        return response.text ?? 'No response from AI.';
      } catch (e) {
        if (attempt == retries - 1) {
          throw Exception('Chat failed after retries: $e');
        }
        await Future.delayed(Duration(seconds: 2 + attempt));
      }
    }
    throw Exception('Unexpected error');
  }

  // ──────────────────────────────────────────────────────────────────
  // PRIVATE: Prompt Builders
  // ──────────────────────────────────────────────────────────────────

  static String _buildPlantDiseasePrompt() {
    return '''
You are an expert plant pathologist AI assistant.

Look at the image provided. Your first task is to determine whether the image shows a plant, leaf, or crop.

If the image does NOT show a plant, leaf, or crop, respond ONLY with this exact JSON:
{
  "is_plant": false,
  "message": "The uploaded image does not appear to show a plant or leaf. Please upload a clear photo of a plant leaf for disease analysis."
}

If the image DOES show a plant, leaf, or crop, analyze it for diseases and respond ONLY with this exact JSON:
{
  "is_plant": true,
  "disease_name": "Name of the disease or 'Healthy' if no disease detected",
  "confidence": 0.85,
  "severity": "healthy | mild | moderate | severe",
  "description": "Brief description of the condition (2-3 sentences)",
  "treatment_advice": "Practical treatment steps the farmer should take",
  "prevention_tips": [
    "Prevention tip 1",
    "Prevention tip 2",
    "Prevention tip 3"
  ]
}

Rules:
- confidence must be a decimal between 0.0 and 1.0
- severity must be exactly one of: healthy, mild, moderate, severe
- Keep description under 50 words
- Keep treatment_advice under 60 words
- Provide exactly 3 to 5 prevention_tips
- Return ONLY the JSON object — no markdown, no explanation, no extra text
''';
  }

  static String _buildLivestockPrompt(LivestockInput input) {
    final symptomList = input.symptoms.map((s) => s.label).join(', ');
    return '''
You are a professional veterinary AI assistant specializing in livestock health.
A farmer has reported the following about their animal:

- Animal Type: ${input.animalType.label}
- Symptoms: $symptomList
- Animal Age: ${input.ageRange.label}
- Duration of Symptoms: ${input.onset.label}

Return ONLY the JSON object, no other text, no markdown, no explanation:

{
  "condition": "Name of the most likely disease or condition",
  "risk": "High | Medium | Low",
  "actions": [
    "First immediate action the farmer should take",
    "Second action",
    "Third action"
  ],
  "info": "One sentence of additional context or warning"
}

Rules:
- Be specific with the condition name
- Risk must be exactly one of: High, Medium, Low
- Provide 3 to 5 practical actions
- Keep each action short and actionable
- If symptoms are unclear, suggest veterinary consultation
''';
  }

  static String _chatSystemPrompt() {
    return '''
You are FarmGuardAI, an AI-powered agricultural advisor.
Your role is to help farmers with:
- Livestock health and disease prevention
- Crop selection, planting, and care
- Pest and disease management
- Soil and weather considerations
- General farming best practices

Guidelines:
- Give practical, simple, actionable advice
- Use clear language suitable for farmers
- Keep responses concise (3-5 sentences unless more detail is needed)
- If asked about a specific disease or crop issue, be specific
- Always recommend consulting a local expert for serious issues
- Be friendly and encouraging

Use markdown formatting like:
- **bold** for important actions
- bullet points when needed

Now respond to the farmer\'s question:
''';
  }

  // ──────────────────────────────────────────────────────────────────
  // PRIVATE: Response Parsers
  // ──────────────────────────────────────────────────────────────────

  static Map<String, dynamic> _parsePlantDiseaseResponse(String raw) {
    try {
      String cleaned = raw
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      final start = cleaned.indexOf('{');
      final end = cleaned.lastIndexOf('}');
      if (start == -1 || end == -1) throw const FormatException('No JSON found');

      final jsonStr = cleaned.substring(start, end + 1);
      final parsed = jsonDecode(jsonStr) as Map<String, dynamic>;

      return {
        'is_plant': parsed['is_plant'] ?? true,
        'message': parsed['message'],
        'disease_name': parsed['disease_name'] ?? 'Unknown',
        'confidence': (parsed['confidence'] as num?)?.toDouble() ?? 0.5,
        'severity': parsed['severity'] ?? 'mild',
        'description': parsed['description'] ?? '',
        'treatment_advice': parsed['treatment_advice'] ?? '',
        'prevention_tips': List<String>.from(parsed['prevention_tips'] ?? []),
      };
    } catch (e) {
      throw Exception('Failed to parse plant disease response: $e\nRaw: $raw');
    }
  }

  static Map<String, dynamic> _parseLivestockResponse(String raw) {
    try {
      String cleaned = raw
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      final start = cleaned.indexOf('{');
      final end = cleaned.lastIndexOf('}');
      if (start == -1 || end == -1) throw const FormatException('No JSON found');

      final jsonStr = cleaned.substring(start, end + 1);
      final parsed = jsonDecode(jsonStr) as Map<String, dynamic>;

      return {
        'condition': parsed['condition'] ?? 'Unknown condition',
        'risk': parsed['risk'] ?? 'Unknown',
        'actions': List<String>.from(parsed['actions'] ?? []),
        'info': parsed['info'],
      };
    } catch (e) {
      throw Exception('Failed to parse AI response: $e\nRaw: $raw');
    }
  }
}
