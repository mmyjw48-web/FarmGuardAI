import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/crop_model.dart';

// ── Plant Disease Detection State ─────────────────────────────────────
class CropFormState {
  final String? imagePath;
  final bool isLoading;
  final String? errorMessage;
  final DiseaseDetectionResult? result;

  const CropFormState({
    this.imagePath,
    this.isLoading = false,
    this.errorMessage,
    this.result,
  });

  bool get hasImage => imagePath != null && imagePath!.trim().isNotEmpty;
  bool get canAnalyze => hasImage && !isLoading;

  CropFormState copyWith({
    String? imagePath,
    bool? isLoading,
    String? errorMessage,
    DiseaseDetectionResult? result,
    bool clearImage = false,
    bool clearError = false,
    bool clearResult = false,
  }) {
    return CropFormState(
      imagePath: clearImage ? null : imagePath ?? this.imagePath,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      result: clearResult ? null : result ?? this.result,
    );
  }
}

// ── Plant Disease Notifier ────────────────────────────────────────────
class CropNotifier extends StateNotifier<CropFormState> {
  CropNotifier() : super(const CropFormState());

  void setImage(String path) {
    state = state.copyWith(
      imagePath: path,
      clearError: true,
      clearResult: true,
    );
  }

  void clearImage() {
    state = state.copyWith(
      clearImage: true,
      clearError: true,
      clearResult: true,
    );
  }

  Future<DiseaseDetectionResult?> analyze() async {
    if (!state.hasImage) {
      state = state.copyWith(
        errorMessage: 'Please select or capture a plant leaf image first.',
      );
      return null;
    }

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearResult: true,
    );

    try {
      await Future.delayed(const Duration(seconds: 2));

      final result = DiseaseDetectionResult.fakeResult(
        imagePath: state.imagePath!,
      );

      state = state.copyWith(
        isLoading: false,
        result: result,
      );

      return result;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Analysis failed. Please try again.',
      );
      return null;
    }
  }

  void reset() => state = const CropFormState();
}

// ── Provider ──────────────────────────────────────────────────────────
final cropProvider = StateNotifierProvider<CropNotifier, CropFormState>(
  (ref) => CropNotifier(),
);