import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/gemini_service.dart';
import '../../../shared/widgets/loading_overlay.dart';
import '../models/crop_model.dart';
import '../widgets/crop_widgets.dart';

class _PlantDiseaseState {
  final String? imagePath;
  final bool isAnalyzing;
  final String? errorMessage;

  const _PlantDiseaseState({
    this.imagePath,
    this.isAnalyzing = false,
    this.errorMessage,
  });

  bool get hasImage => imagePath != null;

  _PlantDiseaseState copyWith({
    String? imagePath,
    bool? isAnalyzing,
    String? errorMessage,
    bool clearImage = false,
    bool clearError = false,
  }) {
    return _PlantDiseaseState(
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class _PlantDiseaseNotifier extends StateNotifier<_PlantDiseaseState> {
  _PlantDiseaseNotifier() : super(const _PlantDiseaseState());

  final _picker = ImagePicker();

  Future<void> pickFromGallery() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1024,
      );
      if (file != null) {
        state = state.copyWith(imagePath: file.path, clearError: true);
      }
    } catch (e) {
      state = state.copyWith(
          errorMessage: 'Could not open gallery. Please try again.');
    }
  }

  Future<void> pickFromCamera() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1024,
      );
      if (file != null) {
        state = state.copyWith(imagePath: file.path, clearError: true);
      }
    } catch (e) {
      state = state.copyWith(
          errorMessage: 'Could not open camera. Please try again.');
    }
  }

  void clearImage() {
    state = state.copyWith(clearImage: true, clearError: true);
  }

  /// Sends the image to Gemini for real plant disease detection.
  Future<DiseaseDetectionResult?> analyzeImage() async {
    if (!state.hasImage) {
      state = state.copyWith(errorMessage: AppStrings.noImageSelected);
      return null;
    }

    state = state.copyWith(isAnalyzing: true, clearError: true);

    try {
      final result = await GeminiService.detectPlantDisease(state.imagePath!);

      state = state.copyWith(isAnalyzing: false);

      // If AI says image is not a plant, show message and return null
      if (result['is_plant'] == false) {
        state = state.copyWith(
          isAnalyzing: false,
          errorMessage: result['message'] as String? ??
              'Please upload a clear plant leaf image.',
        );
        return null;
      }

      final severityStr = result['severity'] as String? ?? 'mild';
      final severity = DiseaseSeverity.values.firstWhere(
        (s) => s.name == severityStr,
        orElse: () => DiseaseSeverity.mild,
      );

      return DiseaseDetectionResult(
        diseaseName: result['disease_name'] as String? ?? 'Unknown',
        confidence: (result['confidence'] as num?)?.toDouble() ?? 0.5,
        description: result['description'] as String? ?? '',
        treatmentAdvice: result['treatment_advice'] as String? ?? '',
        preventionTips: List<String>.from(result['prevention_tips'] ?? []),
        severity: severity,
        imagePath: state.imagePath!,
      );
    } catch (e) {
      state = state.copyWith(
        isAnalyzing: false,
        errorMessage:
            'Analysis failed: ${e.toString().replaceAll('Exception: ', '')}',
      );
      return null;
    }
  }
}

final _plantDiseaseProvider = StateNotifierProvider.autoDispose<
    _PlantDiseaseNotifier, _PlantDiseaseState>(
  (ref) => _PlantDiseaseNotifier(),
);

// ── Screen ─────────────────────────────────────────────────────────────
class CropInputScreen extends ConsumerWidget {
  const CropInputScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(_plantDiseaseProvider);
    final notifier = ref.read(_plantDiseaseProvider.notifier);

    ref.listen(_plantDiseaseProvider, (prev, next) {
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    });

    return LoadingOverlay(
      isLoading: state.isAnalyzing,
      message: AppStrings.analyzingDisease,
      child: Scaffold(
        // backgroundColor: AppColors.scaffoldBg,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text(AppStrings.plantDiseaseTitle),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
            onPressed: () {
              if (context.canPop()) context.pop();
            },
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DescriptionBanner(),
              const SizedBox(height: 24),
              if (!state.hasImage)
                ImageUploadPlaceholder(
                  onGallery: notifier.pickFromGallery,
                  onCamera: notifier.pickFromCamera,
                )
              else
                ImagePreviewCard(
                  imagePath: state.imagePath!,
                  onChangeImage: notifier.clearImage,
                ),
              const SizedBox(height: 28),
              _TipsRow(),
              const SizedBox(height: 32),
              _AnalyzeDiseaseButton(
                hasImage: state.hasImage,
                onPressed: () => _handleAnalyze(context, ref),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleAnalyze(BuildContext context, WidgetRef ref) async {
    final result =
        await ref.read(_plantDiseaseProvider.notifier).analyzeImage();
    if (result != null && context.mounted) {
      context.push(
        AppRoutes.cropResult,
        extra: {
          'diseaseName': result.diseaseName,
          'confidence': result.confidence,
          'description': result.description,
          'treatmentAdvice': result.treatmentAdvice,
          'preventionTips': result.preventionTips,
          'severity': result.severity.name,
          'imagePath': result.imagePath,
        },
      );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Description Banner
// ─────────────────────────────────────────────────────────────────────────
class _DescriptionBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.08),
            AppColors.teal.withOpacity(0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryPale,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.biotech_outlined,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppStrings.plantDiseaseSubtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Tips Row  (3 clean tip chips)
// ─────────────────────────────────────────────────────────────────────────
class _TipsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const tips = [
      (Icons.wb_sunny_outlined, 'Good lighting'),
      (Icons.center_focus_strong, 'Clear focus'),
      (Icons.crop_free_outlined, 'Leaf in frame'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Photo Tips',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 10),
        Row(
          children: tips.map((t) {
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.grey200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primaryPale,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(t.$1, color: AppColors.primary, size: 18),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t.$2,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Analyze Disease Button
// ─────────────────────────────────────────────────────────────────────────
class _AnalyzeDiseaseButton extends StatelessWidget {
  final bool hasImage;
  final VoidCallback onPressed;

  const _AnalyzeDiseaseButton(
      {required this.hasImage, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: hasImage
            ? const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
              )
            : null,
        color: hasImage ? null : AppColors.grey200,
        boxShadow: hasImage
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                )
              ]
            : [],
      ),
      child: ElevatedButton.icon(
        onPressed: hasImage ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: hasImage ? AppColors.white : AppColors.grey400,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        icon: const Icon(Icons.search_rounded, size: 22),
        label: const Text(
          AppStrings.analyzeDisease,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
