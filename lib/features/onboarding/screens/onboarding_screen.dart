import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/router/app_router.dart';
import '../models/onboarding_data.dart';
import '../widgets/onboarding_card.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  static const int _totalPages = 3;

  final List<OnboardingData> _slides = const [
    OnboardingData(
      title: 'Smart Livestock Diagnosis',
      subtitle: 'Describe your animal\'s symptoms and get AI-powered health insights in seconds.',
      bulletPoints: [
        'Detect common livestock diseases early',
        'AI-guided recommendations per animal type',
        'Save and track animal health records',
      ],
      imagePath: AppAssets.onboarding1,
      fallbackIcon: Icons.pets_outlined,
      slideIndex: 0,
    ),
    OnboardingData(
      title: 'Plant Disease Detection',
      subtitle: 'Upload a leaf photo and let the AI identify diseases and suggest treatment.',
      bulletPoints: [
        'Photo-based plant disease identification',
        'Treatment and prevention advice',
        'Works on common crops and vegetables',
      ],
      imagePath: AppAssets.onboarding2,
      fallbackIcon: Icons.yard_outlined,
      slideIndex: 1,
    ),
    OnboardingData(
      title: 'AI Farm Assistant',
      subtitle:
          'Chat with FarmGuardAI for farming advice anytime — from soil tips to seasonal guidance. '
          'Your data stays private on your device.',
      imagePath: AppAssets.onboarding3,
      fallbackIcon: Icons.smart_toy_outlined,
      slideIndex: 2,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);
    if (!mounted) return;
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLast = _currentPage == _totalPages - 1;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121A14) : AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar: app name + skip ───────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPale,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.agriculture_rounded,
                            color: AppColors.primary, size: 16),
                        const SizedBox(width: 5),
                        Text(
                          AppStrings.appName,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _finishOnboarding,
                    child: Text(
                      AppStrings.skip,
                      style: TextStyle(
                        color: isDark ? Colors.white54 : AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── PageView ───────────────────────────────────────────
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _totalPages,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (_, i) => OnboardingCard(data: _slides[i]),
              ),
            ),

            // ── Dot indicators ─────────────────────────────────────
            _DotRow(current: _currentPage, total: _totalPages, controller: _pageController),

            const SizedBox(height: 28),

            // ── Next / Enter button ────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: ElevatedButton(
                    key: ValueKey(isLast),
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                      elevation: 0,
                    ),
                    child: Text(
                      isLast ? AppStrings.enterApp : AppStrings.next,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }
}

class _DotRow extends StatelessWidget {
  final int current;
  final int total;
  final PageController controller;

  const _DotRow({required this.current, required this.total, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final active = i == current;
        return GestureDetector(
          onTap: () => controller.animateToPage(
            i,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: active ? 28 : 9,
            height: 9,
            decoration: BoxDecoration(
              color: active ? AppColors.primary : AppColors.grey200,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        );
      }),
    );
  }
}
