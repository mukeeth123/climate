import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/colors.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.shield_outlined, color: AppColors.primary, size: 48),
              ).animate(onPlay: (controller) => controller.repeat(reverse: true))
               .scaleXY(begin: 1.0, end: 1.1, duration: 1.seconds, curve: Curves.easeInOut)
               .shimmer(duration: 2.seconds),
              const SizedBox(height: 32),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(bounds),
                child: const Text(
                  'Welcome to\nClimateGuard Copilot',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
              ).animate().fade(delay: 200.ms).slideY(begin: 0.2, end: 0).shimmer(duration: 2.seconds, delay: 1.seconds),
              const SizedBox(height: 16),
              const Text(
                'Your intelligent companion for monitoring, analyzing, and mitigating physical climate risks across your assets.',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary, height: 1.5),
              ).animate().fade(delay: 400.ms).slideY(begin: 0.2, end: 0),
              const SizedBox(height: 48),
              Expanded(
                child: Column(
                  children: [
                    _buildFeatureItem(
                      icon: Icons.precision_manufacturing_outlined,
                      title: 'Asset Monitoring',
                      description: 'Keep track of all your facilities in real-time.',
                    ),
                    const SizedBox(height: 24),
                    _buildFeatureItem(
                      icon: Icons.analytics_outlined,
                      title: 'Risk Analysis',
                      description: 'Identify extreme weather risks before they hit.',
                    ),
                    const SizedBox(height: 24),
                    _buildFeatureItem(
                      icon: Icons.chat_bubble_outline,
                      title: 'AI Copilot',
                      description: 'Generate mitigation checklists and reports instantly.',
                    ),
                  ].animate(interval: 200.ms).fade(delay: 600.ms).slideX(begin: 0.1, end: 0),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/copilot'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text(
                    'Continue to AI Copilot',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ).animate(onPlay: (controller) => controller.repeat(reverse: true))
               .shimmer(duration: 2.seconds, delay: 2.seconds)
               .scaleXY(begin: 1.0, end: 1.02, duration: 1.seconds, curve: Curves.easeInOut),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem({required IconData icon, required String title, required String description}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, color: AppColors.primary, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.onSurface),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
