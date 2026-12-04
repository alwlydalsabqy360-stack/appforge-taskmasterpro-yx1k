import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ProgressSummaryCard extends StatelessWidget {
  final int totalCount;
  final int completedCount;
  final int pendingCount;
  final int highPriorityCount;
  final double completionRate;

  const ProgressSummaryCard({
    super.key,
    required this.totalCount,
    required this.completedCount,
    required this.pendingCount,
    required this.highPriorityCount,
    required this.completionRate,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.nightMilkyCard : AppColors.darkMilky;
    final primaryText = isDark ? AppColors.nightMilkyAccent : AppColors.milkyOffWhite;
    final subText = isDark
        ? AppColors.nightMilkyMuted
        : AppColors.milkyOffWhite.withValues(alpha: 0.78);
    final percentage = (completionRate * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: isDark
            ? Border.all(color: AppColors.nightMilkyBorder, width: 1)
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إنجازك اليومي',
                  style: TextStyle(
                    color: subText,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  totalCount == 0
                      ? 'ابدأ بإضافة مهمتك الأولى'
                      : '$completedCount من $totalCount مهام منجزة',
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatPill(
                      label: 'المتبقية: $pendingCount',
                      bgColor: primaryText.withValues(alpha: 0.14),
                      textColor: primaryText,
                    ),
                    if (highPriorityCount > 0)
                      _StatPill(
                        label: 'أولوية عالية: $highPriorityCount',
                        bgColor: AppColors.priorityHigh.withValues(alpha: 0.25),
                        textColor: isDark
                            ? const Color(0xFFF3B8A7)
                            : const Color(0xFFFFDFD6),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 78,
            height: 78,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: completionRate,
                  strokeWidth: 7,
                  strokeCap: StrokeCap.round,
                  backgroundColor: primaryText.withValues(alpha: 0.18),
                  valueColor: AlwaysStoppedAnimation<Color>(primaryText),
                ),
                Center(
                  child: Text(
                    '$percentage%',
                    style: TextStyle(
                      color: primaryText,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;

  const _StatPill({
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
