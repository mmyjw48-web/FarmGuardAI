import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(context, 'FarmGuardAI Privacy Policy'),
            _body(context, 'Last updated: June 2025'),
            const SizedBox(height: 24),

            _section(context, 'About FarmGuardAI',
              'FarmGuardAI is an AI-powered mobile application designed to assist '
              'farmers with plant disease detection, livestock health diagnosis, and '
              'agricultural decision-making. This policy explains how we handle '
              'your data.'),

            _section(context, 'Google Sign-In',
              'FarmGuardAI may offer Google Sign-In as an authentication option. '
              'When you sign in with Google, we receive your name, email address, '
              'and profile photo from Google. This information is stored in Firebase '
              'Authentication and Firestore to maintain your account. We do not '
              'share your Google account data with third parties.'),

            _section(context, 'Plant Images',
              'When you upload or capture a plant leaf image for disease detection, '
              'the image is sent to the Google Gemini AI service for analysis. '
              'Images are processed transiently and are not permanently stored on '
              'our servers. The image may be retained temporarily in device cache.'),

            _section(context, 'Animal and Farm Records',
              'Animal records you create (name, type, age, disease data) are stored '
              'locally on your device using SQLite. This data does not leave your '
              'device unless you explicitly export it. Your farm name is saved to '
              'your Firestore profile.'),

            _section(context, 'AI Analysis Disclaimer',
              'All AI-generated diagnoses and recommendations — including plant '
              'disease detection, livestock condition analysis, and crop advice — '
              'are provided for informational and guidance purposes only.\n\n'
              'FarmGuardAI does not guarantee the accuracy, completeness, or '
              'suitability of any AI-generated output. Results should NOT be '
              'treated as a substitute for professional agricultural, veterinary, '
              'or medical advice.'),

            _section(context, 'Local Database and Storage',
              'Animal and farm records are stored in a local SQLite database on '
              'your device. App preferences (such as dark mode settings and '
              'onboarding status) are stored using SharedPreferences. This data '
              'remains on your device and is not transmitted to external servers '
              'unless otherwise stated.'),

            _section(context, 'No Guarantee of Diagnosis',
              'FarmGuardAI is not a certified veterinary, medical, or agricultural '
              'diagnostic tool. The app\'s AI analysis is experimental and '
              'supplementary. Always consult a qualified veterinarian, agronomist, '
              'or certified agricultural expert for serious health concerns about '
              'your animals or crops.'),

            _section(context, 'Recommendation to Consult Experts',
              'For any serious plant disease outbreak, livestock illness, or '
              'agricultural emergency, we strongly recommend:\n\n'
              '- Consulting a licensed veterinarian for animal health issues\n'
              '- Contacting your local agricultural extension officer\n'
              '- Seeking advice from a certified agronomist or crop specialist\n'
              '- Reporting disease outbreaks to the relevant authorities'),

            _section(context, 'Contact',
              'If you have questions about this privacy policy or how your data '
              'is used, please contact the development team at your institution.'),

            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryPale,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'FarmGuardAI - AI-Powered Smart Farming Assistant\n'
                      'Developed for educational and research purposes.\n'
                      'Version 1.0.0',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.primary,
                            height: 1.5,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _body(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
      ),
    );
  }

  Widget _section(BuildContext context, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
          ),
          const SizedBox(height: 8),
          Divider(color: AppColors.divider, thickness: 0.8),
        ],
      ),
    );
  }
}
