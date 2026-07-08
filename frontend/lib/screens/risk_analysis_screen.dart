import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/colors.dart';

class RiskAnalysisScreen extends StatelessWidget {
  final String assetId;
  const RiskAnalysisScreen({super.key, required this.assetId});

  @override
  Widget build(BuildContext context) {
    final isSafe = assetId == 'factory-a';
    final name = isSafe ? 'Factory A' : 'Warehouse B';
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Risk Analysis'),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Analysis Report',
              style: TextStyle(fontSize: 16, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 32),
            _buildScoreCard(
              title: 'Overall Safety Score',
              score: isSafe ? 92 : 65,
              color: isSafe ? AppColors.safe : AppColors.warning,
            ),
            const SizedBox(height: 24),
            const Text(
              'Risk Factors',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.onSurface),
            ),
            const SizedBox(height: 16),
            _buildRiskFactor('Extreme Temperatures', isSafe ? 0.2 : 0.6, isSafe ? AppColors.safe : AppColors.warning),
            const SizedBox(height: 12),
            _buildRiskFactor('Flooding Potential', isSafe ? 0.1 : 0.4, isSafe ? AppColors.safe : AppColors.warning),
            const SizedBox(height: 12),
            _buildRiskFactor('Wind Damage', isSafe ? 0.3 : 0.7, isSafe ? AppColors.safe : AppColors.critical),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.primary, size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      isSafe 
                        ? 'This asset is currently under low risk. No immediate action required.' 
                        : 'Elevated risks detected. Please check the Copilot for a detailed mitigation checklist.',
                      style: const TextStyle(color: AppColors.onSurface, fontSize: 14, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ].animate(interval: 100.ms).fade(duration: 400.ms).slideX(begin: 0.1, end: 0, curve: Curves.easeOut),
        ),
      ),
    );
  }

  Widget _buildScoreCard({required String title, required int score, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.onSurface)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              '$score / 100',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ).animate().scale(delay: 600.ms, duration: 400.ms, curve: Curves.easeOutBack),
        ],
      ),
    );
  }

  Widget _buildRiskFactor(String title, double factor, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.onSurface)),
            Text('${(factor * 100).toInt()}%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: factor,
            backgroundColor: AppColors.border,
            color: color,
            minHeight: 8,
          ),
        ).animate().scaleX(begin: 0, end: 1, duration: 800.ms, curve: Curves.easeOut, alignment: Alignment.centerLeft),
      ],
    );
  }
}
