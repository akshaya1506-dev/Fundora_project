import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/fund_transaction.dart';

/// Pill-shaped trust badge showing ledger hash verification state.
class VerificationBadge extends StatelessWidget {
  final VerificationStatus status;
  final bool compact;

  const VerificationBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color fg;
    final Color bg;
    final IconData icon;
    final String label;

    switch (status) {
      case VerificationStatus.verified:
        fg = isDark ? AppColors.skyBright : AppColors.azure;
        bg = isDark ? const Color(0xFF103052) : AppColors.skyTint;
        icon = Icons.verified_rounded;
        label = 'Verified';
      case VerificationStatus.pending:
        fg = AppColors.warning;
        bg = isDark ? AppColors.warningBgDark : AppColors.warningBgLight;
        icon = Icons.schedule_rounded;
        label = 'Pending';
      case VerificationStatus.flagged:
        fg = AppColors.outflow;
        bg = isDark ? AppColors.outflowBgDark : AppColors.outflowBgLight;
        icon = Icons.error_outline_rounded;
        label = 'Flagged';
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 12 : 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
