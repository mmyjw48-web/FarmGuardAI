import 'package:flutter/material.dart';

class OnboardingData {
  final String title;
  final String? subtitle;
  final List<String> bulletPoints;
  final String imagePath;
  final IconData fallbackIcon;
  final int slideIndex;

  const OnboardingData({
    required this.title,
    this.subtitle,
    this.bulletPoints = const [],
    required this.imagePath,
    required this.fallbackIcon,
    required this.slideIndex,
  });
}
