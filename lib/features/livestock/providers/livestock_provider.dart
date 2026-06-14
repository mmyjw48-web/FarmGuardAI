import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../models/livestock_model.dart';
import '../../../core/services/gemini_service.dart';

// ── Livestock Form State ───────────────────────────────────────────────
class LivestockFormState {
  final AnimalType? selectedAnimal;
  final List<Symptom> selectedSymptoms;
  final AgeRange? selectedAge;
  final SymptomOnset? selectedOnset;
  final bool isLoading;
  final String? errorMessage;
  final DiagnosisResult? result;

  const LivestockFormState({
    this.selectedAnimal,
    this.selectedSymptoms = const [],
    this.selectedAge,
    this.selectedOnset,
    this.isLoading = false,
    this.errorMessage,
    this.result,
  });

  bool get canAnalyze =>
      selectedAnimal != null &&
      selectedSymptoms.isNotEmpty &&
      selectedAge != null &&
      selectedOnset != null;

  LivestockFormState copyWith({
    AnimalType? selectedAnimal,
    List<Symptom>? selectedSymptoms,
    AgeRange? selectedAge,
    SymptomOnset? selectedOnset,
    bool? isLoading,
    String? errorMessage,
    DiagnosisResult? result,
    bool clearError = false,
    bool clearResult = false,
  }) {
    return LivestockFormState(
      selectedAnimal: selectedAnimal ?? this.selectedAnimal,
      selectedSymptoms: selectedSymptoms ?? this.selectedSymptoms,
      selectedAge: selectedAge ?? this.selectedAge,
      selectedOnset: selectedOnset ?? this.selectedOnset,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      result: clearResult ? null : (result ?? this.result),
    );
  }
}

// ── Livestock Notifier ─────────────────────────────────────────────────
class LivestockNotifier extends StateNotifier<LivestockFormState> {
  LivestockNotifier() : super(const LivestockFormState());

  void selectAnimal(AnimalType animal) {
    state = state.copyWith(selectedAnimal: animal, selectedSymptoms: []);
  }

  void toggleSymptom(Symptom symptom) {
    final current = List<Symptom>.from(state.selectedSymptoms);
    if (current.contains(symptom)) {
      current.remove(symptom);
    } else {
      current.add(symptom);
    }
    state = state.copyWith(selectedSymptoms: current);
  }

  void selectAge(AgeRange age) => state = state.copyWith(selectedAge: age);
  void selectOnset(SymptomOnset onset) => state = state.copyWith(selectedOnset: onset);

  Future<DiagnosisResult?> analyze({int? linkedAnimalId}) async {
    if (!state.canAnalyze) return null;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final input = LivestockInput(
        animalType: state.selectedAnimal!,
        symptoms: state.selectedSymptoms,
        ageRange: state.selectedAge!,
        onset: state.selectedOnset!,
      );

      final rawResult = await GeminiService.diagnoseLivestock(input);
      final result = DiagnosisResult.fromAiResponse(rawResult);

      state = state.copyWith(isLoading: false, result: result);

      // ── Auto-save result to DB ──────────────────────────────
      await _saveResult(result, linkedAnimalId: linkedAnimalId);

      return result;
    } catch (e) {
      final fallback = DiagnosisResult.error();
      state = state.copyWith(
        isLoading: false,
        result: fallback,
        errorMessage: 'AI service unavailable. Showing general guidance.',
      );
      return fallback;
    }
  }

  Future<void> _saveResult(DiagnosisResult result, {int? linkedAnimalId}) async {
    try {
      final db = await AppDatabase.instance.database;
      await db.insert('livestock_results', {
        'animal_id': linkedAnimalId,
        'animal_type': state.selectedAnimal?.label ?? '',
        'symptoms': jsonEncode(state.selectedSymptoms.map((s) => s.label).toList()),
        'age_range': state.selectedAge?.label ?? '',
        'onset': state.selectedOnset?.label ?? '',
        'condition_name': result.possibleCondition,
        'risk_level': result.riskLevel.label,
        'actions': jsonEncode(result.recommendedActions),
        'additional_info': result.additionalInfo,
        'diagnosed_at': DateTime.now().toIso8601String(),
      });
    } catch (_) {
      // Saving failure should not crash the app
    }
  }

  void reset() => state = const LivestockFormState();
}

// ── Provider ───────────────────────────────────────────────────────────
final livestockProvider = StateNotifierProvider<LivestockNotifier, LivestockFormState>(
  (ref) => LivestockNotifier(),
);
