import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/database/app_database.dart';
import '../../../core/router/app_router.dart';
import '../models/crop_model.dart';
import '../widgets/crop_widgets.dart';

class CropResultScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> result;
  const CropResultScreen({super.key, required this.result});

  @override
  ConsumerState<CropResultScreen> createState() => _CropResultScreenState();
}

class _CropResultScreenState extends ConsumerState<CropResultScreen> {
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _autoSave();
  }

  Future<void> _autoSave() async {
    try {
      final db = await AppDatabase.instance.database;
      await db.insert('plant_results', {
        'image_path': widget.result['imagePath'] as String? ?? '',
        'is_plant': 1,
        'disease_name': widget.result['diseaseName'] as String? ?? 'Unknown',
        'confidence': (widget.result['confidence'] as num?)?.toDouble() ?? 0.0,
        'severity': widget.result['severity'] as String? ?? 'mild',
        'description': widget.result['description'] as String? ?? '',
        'treatment_advice': widget.result['treatmentAdvice'] as String? ?? '',
        'prevention_tips': jsonEncode(
            List<String>.from(widget.result['preventionTips'] ?? [])),
        'analyzed_at': DateTime.now().toIso8601String(),
      });
      if (mounted) setState(() => _saved = true);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final diseaseName     = widget.result['diseaseName']     as String? ?? 'Unknown';
    final confidence      = (widget.result['confidence']     as num?)?.toDouble() ?? 0.0;
    final description     = widget.result['description']     as String? ?? '';
    final treatmentAdvice = widget.result['treatmentAdvice'] as String? ?? '';
    final tips            = List<String>.from(widget.result['preventionTips'] ?? []);
    final severityName    = widget.result['severity']        as String? ?? 'moderate';
    final imagePath       = widget.result['imagePath']       as String? ?? '';

    final severity = DiseaseSeverity.values.firstWhere(
      (s) => s.name == severityName,
      orElse: () => DiseaseSeverity.moderate,
    );

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, imagePath, diseaseName),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 20),
                if (_saved)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline, color: AppColors.riskLow, size: 16),
                        const SizedBox(width: 6),
                        Text('Result saved to history', style: TextStyle(fontSize: 12, color: AppColors.riskLow)),
                      ],
                    ),
                  ),
                _DiseaseNameRow(name: diseaseName, confidence: confidence, severity: severity),
                const SizedBox(height: 16),
                DiseaseInfoCard(
                  icon: Icons.info_outline_rounded,
                  iconColor: AppColors.info,
                  title: AppStrings.diseaseDescription,
                  child: Text(description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary, height: 1.6)),
                ),
                DiseaseInfoCard(
                  icon: Icons.medical_services_outlined,
                  iconColor: AppColors.teal,
                  title: AppStrings.treatmentAdvice,
                  child: Text(treatmentAdvice,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary, height: 1.6)),
                ),
                DiseaseInfoCard(
                  icon: Icons.shield_outlined,
                  iconColor: AppColors.primary,
                  title: AppStrings.preventionTips,
                  child: Column(
                    children: tips.asMap().entries
                        .map((e) => PreventionTipItem(index: e.key + 1, text: e.value))
                        .toList(),
                  ),
                ),
                _DisclaimerBox(),
                const SizedBox(height: 28),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text(AppStrings.analyzeAnother, textAlign: TextAlign.center),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => context.go(AppRoutes.home),
                      icon: const Icon(Icons.home_rounded, size: 18),
                      label: const Text(AppStrings.backHome),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, String imagePath, String name) {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: Colors.black.withOpacity(0.25), shape: BoxShape.circle),
          child: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.white),
        ),
        onPressed: () => context.pop(),
      ),
      title: const Text(AppStrings.diseaseDetected,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            imagePath.isNotEmpty
                ? Image.file(File(imagePath), fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _imageFallback())
                : _imageFallback(),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.55)],
                  stops: const [0.5, 1.0],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageFallback() => Container(
    color: AppColors.primaryPale,
    child: const Center(child: Icon(Icons.yard_outlined, size: 80, color: AppColors.primary)),
  );
}

class _DiseaseNameRow extends StatelessWidget {
  final String name;
  final double confidence;
  final DiseaseSeverity severity;
  const _DiseaseNameRow({required this.name, required this.confidence, required this.severity});

  Color get _severityColor {
    switch (severity) {
      case DiseaseSeverity.severe:   return AppColors.riskHigh;
      case DiseaseSeverity.moderate: return AppColors.riskMedium;
      case DiseaseSeverity.mild:     return AppColors.riskLow;
      case DiseaseSeverity.healthy:  return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: _severityColor.withOpacity(0.15), blurRadius: 14, offset: const Offset(0, 5))],
        border: Border.all(color: _severityColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.diseaseName, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(children: [
            ConfidenceBadge(confidence: confidence),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: _severityColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _severityColor.withOpacity(0.35)),
              ),
              child: Text(severity.label,
                style: TextStyle(color: _severityColor, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ]),
        ],
      ),
    );
  }
}

class _DisclaimerBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(AppStrings.detectionDisclaimer,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5)),
          ),
        ],
      ),
    );
  }
}
