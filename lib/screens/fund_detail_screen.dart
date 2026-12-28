import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/date_formatter.dart';
import '../database/seed_data.dart';
import '../models/fund_transaction.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_card.dart';
import '../widgets/verification_badge.dart';

/// Detailed Fund Information page showing target amount, collected amount,
/// expenses, available balance, funding progress bar, metadata, and activity.
class FundDetailScreen extends StatelessWidget {
  final String id;
  final String name;
  final String description;
  final String category;
  final int targetAmountCents;
  final int collectedAmountCents;
  final int expensesCents;
  final int balanceCents;
  final int memberCount;
  final DateTime createdAt;
  final bool isArchived;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleArchive;

  const FundDetailScreen({
    super.key,
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.targetAmountCents,
    required this.collectedAmountCents,
    required this.expensesCents,
    required this.balanceCents,
    required this.memberCount,
    required this.createdAt,
    required this.isArchived,
    this.onEdit,
    this.onToggleArchive,
  });

  double get _progress {
    if (targetAmountCents <= 0) return 0;
    final ratio = collectedAmountCents / targetAmountCents;
    return ratio > 1.0 ? 1.0 : ratio;
  }

  int get _remainingCents {
    final diff = targetAmountCents - collectedAmountCents;
    return diff > 0 ? diff : 0;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final textTheme = Theme.of(context).textTheme;
    final pct = (_progress * 100).round();
    final recentTx = SeedData.transactions.take(4).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fund Information'),
        actions: [
          if (onEdit != null)
            IconButton(
              tooltip: 'Edit fund',
              onPressed: () {
                Navigator.of(context).pop();
                onEdit!();
              },
              icon: const Icon(Icons.edit_outlined),
            ),
          if (onToggleArchive != null)
            IconButton(
              tooltip: isArchived ? 'Restore fund' : 'Archive fund',
              onPressed: () {
                Navigator.of(context).pop();
                onToggleArchive!();
              },
              icon: Icon(
                isArchived
                    ? Icons.unarchive_outlined
                    : Icons.archive_outlined,
              ),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 12, bottom: 32),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero header card with balance + progress bar
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: AppColors.heroCardGradient,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x330B2144),
                        blurRadius: 24,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x28FFFFFF),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isArchived ? 'Archived' : category,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '$memberCount contributors',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.skyBright,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        name,
                        style: textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: textTheme.bodySmall?.copyWith(
                          color: const Color(0xFFD6EAFF),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'AVAILABLE BALANCE',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.skyBright,
                                    letterSpacing: 0.9,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormatter.formatCents(balanceCents),
                                  style: textTheme.displaySmall?.copyWith(
                                    color: Colors.white,
                                    fontSize: isDesktop ? 38 : 32,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x28FFFFFF),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '$pct% Funded',
                              style: const TextStyle(
                                color: AppColors.skyBright,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: _progress,
                          minHeight: 11,
                          backgroundColor: const Color(0x33FFFFFF),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.skyBright,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Collected: ${CurrencyFormatter.formatCents(collectedAmountCents)}',
                            style: textTheme.labelSmall?.copyWith(
                              color: const Color(0xFFD6EAFF),
                            ),
                          ),
                          Text(
                            _remainingCents > 0
                                ? '${CurrencyFormatter.formatCents(_remainingCents)} remaining'
                                : 'Target reached!',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.skyBright,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 4 Metric KPI Cards: Target, Collected, Expenses, Balance
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = isDesktop ? 4 : 2;
                    const spacing = 12.0;
                    final itemWidth =
                        (constraints.maxWidth - spacing * (cols - 1)) / cols;
                    final cards = [
                      StatCard(
                        label: 'Target Amount',
                        value: CurrencyFormatter.formatCents(targetAmountCents),
                        icon: Icons.flag_rounded,
                        accentColor:
                            isDark ? AppColors.skyBright : AppColors.navy,
                        iconBgColor: isDark
                            ? AppColors.darkSurfaceAlt
                            : AppColors.lightSurfaceAlt,
                      ),
                      StatCard(
                        label: 'Collected Amount',
                        value:
                            CurrencyFormatter.formatCents(collectedAmountCents),
                        trendText: '$pct%',
                        icon: Icons.south_west_rounded,
                        accentColor: AppColors.inflow,
                        iconBgColor: isDark
                            ? AppColors.inflowBgDark
                            : AppColors.inflowBgLight,
                      ),
                      StatCard(
                        label: 'Total Expenses',
                        value: CurrencyFormatter.formatCents(expensesCents),
                        icon: Icons.north_east_rounded,
                        accentColor: AppColors.outflow,
                        iconBgColor: isDark
                            ? AppColors.outflowBgDark
                            : AppColors.outflowBgLight,
                      ),
                      StatCard(
                        label: 'Available Balance',
                        value: CurrencyFormatter.formatCents(balanceCents),
                        icon: Icons.account_balance_wallet_rounded,
                        accentColor: isDark ? AppColors.sky : AppColors.azure,
                        iconBgColor: isDark
                            ? const Color(0xFF103052)
                            : AppColors.skyTint,
                      ),
                    ];
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final c in cards)
                          SizedBox(width: itemWidth, child: c),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Fund Details Metadata Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Fund Details', style: textTheme.titleLarge),
                      const SizedBox(height: 12),
                      _InfoRow(
                        label: 'Fund ID',
                        value: id,
                        trailing: IconButton(
                          tooltip: 'Copy Fund ID',
                          icon: const Icon(Icons.copy_rounded, size: 17),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: id));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                content: Text('Copied Fund ID: $id'),
                              ),
                            );
                          },
                        ),
                      ),
                      Divider(height: 1, color: border),
                      _InfoRow(label: 'Category', value: category),
                      Divider(height: 1, color: border),
                      _InfoRow(
                        label: 'Status',
                        value: isArchived ? 'Archived' : 'Active',
                      ),
                      Divider(height: 1, color: border),
                      _InfoRow(
                        label: 'Contributors',
                        value: '$memberCount members',
                      ),
                      Divider(height: 1, color: border),
                      _InfoRow(
                        label: 'Created On',
                        value: DateFormatter.shortDate(createdAt),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Recent activity for this fund
                Text('Recent Fund Activity', style: textTheme.titleLarge),
                const SizedBox(height: 10),
                for (final tx in recentTx) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: tx.type == TransactionType.contribution
                                ? (isDark
                                    ? AppColors.inflowBgDark
                                    : AppColors.inflowBgLight)
                                : (isDark
                                    ? const Color(0xFF103052)
                                    : AppColors.skyTint),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            tx.type == TransactionType.contribution
                                ? Icons.south_west_rounded
                                : Icons.north_east_rounded,
                            color: tx.type == TransactionType.contribution
                                ? AppColors.inflow
                                : (isDark
                                    ? AppColors.skyBright
                                    : AppColors.azure),
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx.title,
                                style: textTheme.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${tx.actorName}  •  ${DateFormatter.shortDate(tx.createdAt)}',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              CurrencyFormatter.formatCents(
                                tx.type == TransactionType.contribution
                                    ? tx.amountCents
                                    : -tx.amountCents,
                                showSign:
                                    tx.type == TransactionType.contribution,
                              ),
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: tx.type == TransactionType.contribution
                                    ? AppColors.inflow
                                    : null,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 3),
                            VerificationBadge(status: tx.status, compact: true),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;

  const _InfoRow({
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(child: Text(label, style: textTheme.bodySmall)),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
