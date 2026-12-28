import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/date_formatter.dart';
import '../database/seed_data.dart';
import '../models/fund_transaction.dart';
import '../widgets/analytics_charts.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_card.dart';
import '../widgets/verification_badge.dart';

/// Interactive Dashboard with welcome message, 4 clickable KPI summary cards
/// (Total Funds, Contributions, Expenses, Available Balance), analytics charts,
/// quick actions, and recent activities.
class DashboardScreen extends StatelessWidget {
  final String userName;
  final String communityName;
  final VoidCallback onViewFunds;
  final VoidCallback onViewContributions;
  final VoidCallback onViewExpenses;
  final VoidCallback onViewLedger;
  final VoidCallback onViewReports;

  const DashboardScreen({
    super.key,
    required this.userName,
    required this.communityName,
    required this.onViewFunds,
    required this.onViewContributions,
    required this.onViewExpenses,
    required this.onViewLedger,
    required this.onViewReports,
  });

  String _firstName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Member';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final fund = SeedData.fund;
    final audit = SeedData.latestAudit;
    final recentTx = SeedData.transactions.take(4).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isWide = !ResponsiveLayout.isMobile(context);
    final textTheme = Theme.of(context).textTheme;

    // Combined reserve across all community pools
    const totalFundsCents = 6915000;

    final kpiCards = [
      (
        StatCard(
          label: 'Total Funds',
          value: CurrencyFormatter.formatCents(totalFundsCents),
          trendText: '3 pools',
          icon: Icons.account_balance_rounded,
          accentColor: isDark ? AppColors.skyBright : AppColors.navy,
          iconBgColor:
              isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt,
        ),
        onViewFunds,
      ),
      (
        StatCard(
          label: 'Contributions',
          value: CurrencyFormatter.formatCents(fund.totalInflowCents),
          trendText: '+12.4%',
          icon: Icons.south_west_rounded,
          accentColor: AppColors.inflow,
          iconBgColor:
              isDark ? AppColors.inflowBgDark : AppColors.inflowBgLight,
        ),
        onViewContributions,
      ),
      (
        StatCard(
          label: 'Expenses',
          value: CurrencyFormatter.formatCents(fund.totalOutflowCents),
          trendText: '32.4%',
          icon: Icons.north_east_rounded,
          accentColor: AppColors.outflow,
          iconBgColor:
              isDark ? AppColors.outflowBgDark : AppColors.outflowBgLight,
        ),
        onViewExpenses,
      ),
      (
        StatCard(
          label: 'Available Balance',
          value: CurrencyFormatter.formatCents(fund.balanceCents),
          trendText: 'Hash OK',
          icon: Icons.account_balance_wallet_rounded,
          accentColor: isDark ? AppColors.sky : AppColors.azure,
          iconBgColor: isDark ? const Color(0xFF103052) : AppColors.skyTint,
        ),
        onViewLedger,
      ),
    ];

    final quickActions = [
      _ActionItem(
        icon: Icons.add_card_rounded,
        label: 'Contributions',
        subtitle: 'View dues & grants',
        color: AppColors.inflow,
        onTap: onViewContributions,
      ),
      _ActionItem(
        icon: Icons.outbound_rounded,
        label: 'Expenses',
        subtitle: 'Track spending',
        color: AppColors.azure,
        onTap: onViewExpenses,
      ),
      _ActionItem(
        icon: Icons.account_balance_wallet_rounded,
        label: 'Funds',
        subtitle: 'Explore pools',
        color: isDark ? AppColors.skyBright : AppColors.navy,
        onTap: onViewFunds,
      ),
      _ActionItem(
        icon: Icons.verified_user_rounded,
        label: 'Audit Report',
        subtitle: 'Verify integrity',
        color: AppColors.sky,
        onTap: onViewReports,
      ),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 16, bottom: 28),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_greeting()}, ${_firstName(userName)}',
                          style: textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Welcome to $communityName — head hash ${audit.headHash} verified across ${audit.checkedEntries} entries.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isDark ? const Color(0xFF103052) : AppColors.skyTint,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color:
                            isDark ? AppColors.navySoft : AppColors.skyBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_user_rounded,
                          size: 14,
                          color: isDark ? AppColors.skyBright : AppColors.azure,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Audit OK',
                          style: textTheme.labelSmall?.copyWith(
                            color:
                                isDark ? AppColors.skyBright : AppColors.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 4 Interactive KPI Summary Cards
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = isDesktop ? 4 : 2;
                  const spacing = 12.0;
                  final itemWidth =
                      (constraints.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final entry in kpiCards)
                        SizedBox(
                          width: itemWidth,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: entry.$2,
                            child: entry.$1,
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),

              // Interactive Analytics Charts
              if (isDesktop)
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: CashflowBarChartCard()),
                    SizedBox(width: 16),
                    Expanded(flex: 4, child: AllocationDonutChartCard()),
                  ],
                )
              else ...[
                const CashflowBarChartCard(),
                const SizedBox(height: 16),
                const AllocationDonutChartCard(),
              ],
              const SizedBox(height: 24),

              // Quick Actions
              Text('Quick Actions', style: textTheme.titleLarge),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = isDesktop ? 4 : 2;
                  const spacing = 12.0;
                  final itemWidth =
                      (constraints.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final action in quickActions)
                        SizedBox(
                          width: itemWidth,
                          child: _QuickActionCard(item: action),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 26),

              // Recent Activities
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Activities', style: textTheme.titleLarge),
                  TextButton(
                    onPressed: onViewLedger,
                    child: Text(
                      'See all',
                      style: textTheme.labelLarge?.copyWith(
                        color: isDark ? AppColors.sky : AppColors.azure,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (!isWide) {
                    return Column(
                      children: [
                        for (final tx in recentTx) ...[
                          _DashboardTxCard(tx: tx),
                          const SizedBox(height: 10),
                        ],
                      ],
                    );
                  }
                  const spacing = 12.0;
                  final itemWidth = (constraints.maxWidth - spacing) / 2;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final tx in recentTx)
                        SizedBox(
                          width: itemWidth,
                          child: _DashboardTxCard(tx: tx),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionItem {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}

class _QuickActionCard extends StatelessWidget {
  final _ActionItem item;

  const _QuickActionCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: item.color.withAlpha(28),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, size: 20, color: item.color),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: textTheme.titleMedium?.copyWith(fontSize: 13.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      item.subtitle,
                      style: textTheme.labelSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardTxCard extends StatelessWidget {
  final FundTransaction tx;

  const _DashboardTxCard({required this.tx});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isInflow = tx.type == TransactionType.contribution;
    final amountColor = isInflow
        ? AppColors.inflow
        : (isDark ? AppColors.darkTextPrimary : AppColors.navy);
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isInflow
                  ? (isDark ? AppColors.inflowBgDark : AppColors.inflowBgLight)
                  : (isDark ? const Color(0xFF103052) : AppColors.skyTint),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isInflow
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              color: isInflow
                  ? AppColors.inflow
                  : (isDark ? AppColors.skyBright : AppColors.azure),
              size: 20,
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
                const SizedBox(height: 3),
                Text(
                  '${tx.category}  •  ${DateFormatter.monthDay(tx.createdAt)}',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.formatCents(
                  isInflow ? tx.amountCents : -tx.amountCents,
                  showSign: isInflow,
                ),
                style: textTheme.titleMedium?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 4),
              VerificationBadge(status: tx.status, compact: true),
            ],
          ),
        ],
      ),
    );
  }
}
