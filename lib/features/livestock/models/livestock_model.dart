import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// ── Animal Type ────────────────────────────────────────────────────────
enum AnimalType {
  sheep,
  cow,
  goat,
  hen,
  camel,
  duck,
  rabbit,
  horse;

  String get label {
    switch (this) {
      case AnimalType.sheep:
        return 'Sheep';
      case AnimalType.cow:
        return 'Cow';
      case AnimalType.goat:
        return 'Goat';
      case AnimalType.hen:
        return 'Hen';
      case AnimalType.camel:
        return 'Camel';
      case AnimalType.duck:
        return 'Duck';
      case AnimalType.rabbit:
        return 'Rabbit';
      case AnimalType.horse:
        return 'Horse';
    }
  }

  // Fallback Material icon
  IconData get icon {
    switch (this) {
      case AnimalType.sheep:
        return Icons.pets;
      case AnimalType.cow:
        return Icons.agriculture;
      case AnimalType.goat:
        return Icons.pets;
      case AnimalType.hen:
        return Icons.egg_alt_outlined;
      case AnimalType.camel:
        return Icons.pets;
      case AnimalType.duck:
        return Icons.water;
      case AnimalType.rabbit:
        return Icons.cruelty_free_outlined;
      case AnimalType.horse:
        return Icons.directions_run;
    }
  }

  // Keep this to avoid errors in livestock_widgets.dart
  IconData get animalIcon => icon;

  String get assetPath {
    switch (this) {
      case AnimalType.sheep:
        return 'assets/icons/animals/sheep.png';
      case AnimalType.cow:
        return 'assets/icons/animals/cow.png';
      case AnimalType.goat:
        return 'assets/icons/animals/goat.png';
      case AnimalType.hen:
        return 'assets/icons/animals/hen.png';
      case AnimalType.camel:
        return 'assets/icons/animals/camel.png';
      case AnimalType.duck:
        return 'assets/icons/animals/duck.png';
      case AnimalType.rabbit:
        return 'assets/icons/animals/rabbit.png';
      case AnimalType.horse:
        return 'assets/icons/animals/horse.png';
    }
  }
}

class AnimalIcon extends StatelessWidget {
  final AnimalType animal;
  final Color color;
  final double size;

  const AnimalIcon({
    super.key,
    required this.animal,
    required this.color,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    final path = animal.assetPath;

    if (path.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        path,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        placeholderBuilder: (_) => Icon(
          animal.icon,
          size: size,
          color: color,
        ),
      );
    } else {
      return Image.asset(
        path,
        width: size,
        height: size,
        fit: BoxFit.contain,
        color: color,
        colorBlendMode: BlendMode.srcIn,
        errorBuilder: (_, __, ___) {
          return Icon(
            animal.icon,
            size: size,
            color: color,
          );
        },
      );
    }
  }
}

// ── Symptom ────────────────────────────────────────────────────────────
enum Symptom {
  fever,
  lossOfAppetite,
  diarrhea,
  cough,
  lethargy,
  weightLoss,
  skinLesions,
  nasalDischarge;

  String get label {
    switch (this) {
      case Symptom.fever:
        return 'Fever';
      case Symptom.lossOfAppetite:
        return 'Loss of Appetite';
      case Symptom.diarrhea:
        return 'Diarrhea';
      case Symptom.cough:
        return 'Cough';
      case Symptom.lethargy:
        return 'Lethargy';
      case Symptom.weightLoss:
        return 'Weight Loss';
      case Symptom.skinLesions:
        return 'Skin Lesions';
      case Symptom.nasalDischarge:
        return 'Nasal Discharge';
    }
  }

  IconData get icon {
    switch (this) {
      case Symptom.fever:
        return Icons.thermostat_outlined;
      case Symptom.lossOfAppetite:
        return Icons.no_food_outlined;
      case Symptom.diarrhea:
        return Icons.water_outlined;
      case Symptom.cough:
        return Icons.air_outlined;
      case Symptom.lethargy:
        return Icons.bedtime_outlined;
      case Symptom.weightLoss:
        return Icons.trending_down;
      case Symptom.skinLesions:
        return Icons.healing_outlined;
      case Symptom.nasalDischarge:
        return Icons.masks_outlined;
    }
  }
}

// ── Age Range ──────────────────────────────────────────────────────────
enum AgeRange {
  under1Year,
  under5Years,
  over5Years;

  String get label {
    switch (this) {
      case AgeRange.under1Year:
        return 'Under 1 year';
      case AgeRange.under5Years:
        return 'Under 5 years';
      case AgeRange.over5Years:
        return 'Over 5 years';
    }
  }
}

// ── Symptom Onset ──────────────────────────────────────────────────────
enum SymptomOnset {
  lessThan3Days,
  under1Week,
  overAWeek;

  String get label {
    switch (this) {
      case SymptomOnset.lessThan3Days:
        return 'Less than 3 days';
      case SymptomOnset.under1Week:
        return 'Under 1 week';
      case SymptomOnset.overAWeek:
        return 'Over a week';
    }
  }
}

// ── Risk Level ─────────────────────────────────────────────────────────
enum RiskLevel {
  low,
  medium,
  high,
  unknown;

  String get label {
    switch (this) {
      case RiskLevel.low:
        return 'Low';
      case RiskLevel.medium:
        return 'Medium';
      case RiskLevel.high:
        return 'High';
      case RiskLevel.unknown:
        return 'Unknown';
    }
  }

  static RiskLevel fromString(String value) {
    final v = value.toLowerCase().trim();
    if (v.contains('high')) return RiskLevel.high;
    if (v.contains('medium') || v.contains('moderate')) return RiskLevel.medium;
    if (v.contains('low')) return RiskLevel.low;
    return RiskLevel.unknown;
  }
}

// ── Livestock Input ────────────────────────────────────────────────────
class LivestockInput {
  final AnimalType animalType;
  final List<Symptom> symptoms;
  final AgeRange ageRange;
  final SymptomOnset onset;

  const LivestockInput({
    required this.animalType,
    required this.symptoms,
    required this.ageRange,
    required this.onset,
  });
}

// ── Diagnosis Result ───────────────────────────────────────────────────
class DiagnosisResult {
  final String possibleCondition;
  final RiskLevel riskLevel;
  final List<String> recommendedActions;
  final String? additionalInfo;

  const DiagnosisResult({
    required this.possibleCondition,
    required this.riskLevel,
    required this.recommendedActions,
    this.additionalInfo,
  });

  factory DiagnosisResult.fromAiResponse(Map<String, dynamic> parsed) {
    return DiagnosisResult(
      possibleCondition: parsed['condition'] ?? 'Unable to determine',
      riskLevel: RiskLevel.fromString(parsed['risk'] ?? ''),
      recommendedActions: (parsed['actions'] is List)
          ? List<String>.from(parsed['actions'])
          : ['Consult a veterinarian for proper guidance.'],
      additionalInfo: parsed['info'],
    );
  }

  factory DiagnosisResult.error() {
    return const DiagnosisResult(
      possibleCondition: 'Analysis unavailable',
      riskLevel: RiskLevel.unknown,
      recommendedActions: [
        'Please consult a local veterinarian.',
        'Monitor the animal closely.',
        'Isolate from other livestock as a precaution.',
      ],
    );
  }
}
