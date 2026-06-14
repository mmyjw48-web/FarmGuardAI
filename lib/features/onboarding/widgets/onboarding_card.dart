import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../models/onboarding_data.dart';

class OnboardingCard extends StatelessWidget {
  final OnboardingData data;
  const OnboardingCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          // ── Illustration ────────────────────────────────────────
          SizedBox(
            height: size.height * 0.30,
            child: data.imagePath.isNotEmpty
                ? Image.asset(
                    data.imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        _FallbackIcon(iconData: data.fallbackIcon, index: data.slideIndex),
                  )
                : _FallbackIcon(iconData: data.fallbackIcon, index: data.slideIndex),
          ),

          const SizedBox(height: 24),

          // ── Title ────────────────────────────────────────────────
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                  height: 1.25,
                ),
          ),

          const SizedBox(height: 20),

          // ── Subtitle (all slides) ────────────────────────────────
          if (data.subtitle != null)
            Text(
              data.subtitle!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.white60 : AppColors.textSecondary,
                    height: 1.55,
                    fontSize: 14,
                  ),
            ),

          const SizedBox(height: 16),

          // ── Bullet Points ────────────────────────────────────────
          if (data.bulletPoints.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: data.bulletPoints
                  .map((pt) => _BulletRow(text: pt, isDark: isDark))
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _BulletRow extends StatelessWidget {
  final String text;
  final bool isDark;
  const _BulletRow({required this.text, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26, height: 26,
            decoration: BoxDecoration(
              color: isDark ? AppColors.primary.withOpacity(0.3) : AppColors.primaryPale,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, color: AppColors.primary, size: 15),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: isDark ? Colors.white70 : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FallbackIcon extends StatelessWidget {
  final IconData iconData;
  final int index;
  const _FallbackIcon({required this.iconData, required this.index});

  static const _gradients = [
    [Color(0xFF3D7A4E), Color(0xFF5A9E6F)],
    [Color(0xFF5BA89A), Color(0xFF7DC4B8)],
    [Color(0xFF7B61FF), Color(0xFFA98CF9)],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _gradients[index % _gradients.length];
    return Center(
      child: Container(
        width: 140, height: 140,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: colors[0].withOpacity(0.35),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Icon(iconData, size: 70, color: Colors.white),
      ),
    );
  }
}
