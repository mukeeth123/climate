import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/colors.dart';
import '../providers/reports_provider.dart';
import 'package:intl/intl.dart';

class ReportDetailsScreen extends ConsumerWidget {
  final String reportId;
  const ReportDetailsScreen({super.key, required this.reportId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(reportsProvider);
    final report = reports.firstWhere((r) => r.id == reportId, orElse: () => throw Exception('Report not found'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Details'),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              report.title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Generated on ${DateFormat.yMMMd().add_jm().format(report.date)}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            _buildSection(
              title: 'Risk Summary',
              content: report.summary,
              icon: Icons.analytics_outlined,
              color: AppColors.primary,
            ),
            const SizedBox(height: 24),
            _buildListSection(
              title: 'Key Findings',
              items: report.keyFindings,
              icon: Icons.search_outlined,
              color: AppColors.warning,
            ),
            const SizedBox(height: 24),
            _buildListSection(
              title: 'Recommended Actions',
              items: report.recommendedActions,
              icon: Icons.check_circle_outline,
              color: AppColors.safe,
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Business Impact',
              content: report.businessImpact,
              icon: Icons.business_center_outlined,
              color: AppColors.critical,
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: 'Explanation',
              content: report.explanation,
              icon: Icons.info_outline,
              color: AppColors.primaryDark,
            ),
          ].animate(interval: 100.ms).fade(duration: 400.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOut),
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String content, required IconData icon, required Color color}) {
    if (content.isEmpty) return const SizedBox.shrink();
    return _buildCard(
      title: title,
      icon: icon,
      color: color,
      child: Text(
        content,
        style: const TextStyle(color: AppColors.onSurface, fontSize: 15, height: 1.5),
      ),
    );
  }

  Widget _buildListSection({required String title, required List<String> items, required IconData icon, required Color color}) {
    if (items.isEmpty) return const SizedBox.shrink();
    return _buildCard(
      title: title,
      icon: icon,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('• ', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
              Expanded(
                child: Text(
                  item.replaceFirst('• ', ''),
                  style: const TextStyle(color: AppColors.onSurface, fontSize: 15, height: 1.5),
                ),
              ),
            ],
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.onSurface),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
