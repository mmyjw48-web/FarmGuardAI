// ─────────────────────────────────────────────────────────────────────────
// Plant Disease Detection Models
// Replaces old Crop Recommendation models.
// File path kept the same so router and providers need no changes.
// ─────────────────────────────────────────────────────────────────────────

// ── Image Source ───────────────────────────────────────────────────────
enum PlantImageSource { gallery, camera }

// ── Disease Severity ───────────────────────────────────────────────────
enum DiseaseSeverity {
  healthy,
  mild,
  moderate,
  severe;

  String get label {
    switch (this) {
      case DiseaseSeverity.healthy:  return 'Healthy';
      case DiseaseSeverity.mild:     return 'Mild';
      case DiseaseSeverity.moderate: return 'Moderate';
      case DiseaseSeverity.severe:   return 'Severe';
    }
  }

  static DiseaseSeverity fromConfidence(double confidence) {
    if (confidence >= 0.85) return DiseaseSeverity.severe;
    if (confidence >= 0.65) return DiseaseSeverity.moderate;
    if (confidence >= 0.40) return DiseaseSeverity.mild;
    return DiseaseSeverity.healthy;
  }
}

// ── Disease Detection Input ────────────────────────────────────────────
class DiseaseDetectionInput {
  final String imagePath;  // local file path from image_picker
  final PlantImageSource source;

  const DiseaseDetectionInput({
    required this.imagePath,
    required this.source,
  });
}

// ── Disease Detection Result ───────────────────────────────────────────
class DiseaseDetectionResult {
  final String diseaseName;
  final double confidence;       // 0.0 – 1.0
  final String description;
  final String treatmentAdvice;
  final List<String> preventionTips;
  final DiseaseSeverity severity;
  final String imagePath;        // shown in result screen

  const DiseaseDetectionResult({
    required this.diseaseName,
    required this.confidence,
    required this.description,
    required this.treatmentAdvice,
    required this.preventionTips,
    required this.severity,
    required this.imagePath,
  });

  /// Confidence as a readable percentage string e.g. "87%"
  String get confidencePercent =>
      '${(confidence * 100).toStringAsFixed(0)}%';

  // ── Fake / static result used during UI development ───────────────
  // Replace this with real Gemini or TFLite call later.
  factory DiseaseDetectionResult.fakeResult({required String imagePath}) {
    return DiseaseDetectionResult(
      diseaseName: 'Tomato Leaf Blight',
      confidence: 0.87,
      description:
          'This disease affects tomato leaves and may cause brown spots '
          'and yellowing. It spreads quickly in humid conditions and can '
          'significantly reduce crop yield if left untreated.',
      treatmentAdvice:
          'Remove infected leaves immediately and dispose of them away '
          'from the garden. Avoid overwatering and ensure good air '
          'circulation. Apply a suitable copper-based fungicide if '
          'infection has spread to more than 30% of the plant.',
      preventionTips: [
        'Keep proper spacing between plants for good air flow.',
        'Avoid wetting leaves when watering — use drip irrigation.',
        'Monitor plants regularly for early signs of discoloration.',
        'Rotate crops each season to prevent soil-borne disease buildup.',
        'Remove plant debris from the soil after harvest.',
      ],
      severity: DiseaseSeverity.moderate,
      imagePath: imagePath,
    );
  }
}