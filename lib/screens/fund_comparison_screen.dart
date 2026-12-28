import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../database/seed_data.dart';
import '../widgets/responsive_layout.dart';

class ComparableFundData {
  final String id;
  final String name;
  final String category;
  final int targetCents;
  final int collectedCents;
  final int expensesCents;
  final int balanceCents;
  final int memberCount;

  const ComparableFundData({
    required this.id,
    required this.name,
    required this.category,
    required this.targetCents,
    required this.collectedCents,
    required this.expensesCents,
    required this.balanceCents,
    required this.memberCount,
  });

  double get progress {
    if (targetCents <= 0) return 0;
    final ratio = collectedCents / targetCents;
    return ratio > 1.0 ? 1.0 : ratio;
  }
}

/// Interactive Fund Comparison page comparing multiple community funds using
/// side-by-side cards, a sortable-style data table, and grouped bar charts.
class FundComparisonScreen extends StatefulWidget {
  const FundComparisonScreen({super.key});

  @override
  State<FundComparisonScreen> createState() => _FundComparisonScreenState();
}

class _FundComparisonScreenState extends State<FundComparisonScreen> {
  static final List<ComparableFundData> _allFunds = [
    ComparableFundData(
      id: SeedData.fund.id,
      name: SeedData.fund.name,
      category: 'General',
      targetCents: 6000000,
      collectedCents: SeedData.fund.totalInflowCents,
      expensesCents: SeedData.fund.totalOutflowCents,
      balanceCents: SeedData.fund.balanceCents,
      memberCount: SeedData.fund.memberCount,
    ),
    const ComparableFundData(
      id: 'fund-relief-02',
      name: 'Emergency Relief Reserve',
      category: 'Relief',
      targetCents: 2000000,
      collectedCents: 1490000,
      expensesCents: 240000,
      balanceCents: 1250000,
      memberCount: 184,
    ),
    const ComparableFundData(
      id: 'fund-youth-03',
      name: 'Neighborhood Youth Fund',
      category: 'Education',
      targetCents: 1200000,
      collectedCents: 1080000,
      expensesCents: 240000,
      balanceCents: 840000,
      memberCount: 142,
    ),
  ];

  late final Set<String> _selectedIds = _allFunds.map((f) => f.id).toSet();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final textTheme = Theme.of(context).textTheme;

    final selectedFunds =
        _allFunds.where((f) => _selectedIds.contains(f.id)).toList();

    final maxMetric = selectedFunds.fold<int>(
      1,
      (prev, f) => math.max(
        prev,
        math.max(f.collectedCents, math.max(f.expensesCents, f.balanceCents)),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Community Funds'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 12, bottom: 32),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select funds to compare target, collections, expenses, balance, and progress.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 12),

                // Fund selection chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final fund in _allFunds)
                      FilterChip(
                        label: Text(fund.name),
                        selected: _selectedIds.contains(fund.id),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedIds.add(fund.id);
                            } else if (_selectedIds.length > 2) {
                              _selectedIds.remove(fund.id);
                            }
                          });
                        },
                        selectedColor: isDark ? AppColors.navyMid : AppColors.skyTint,
                        checkmarkColor:
                            isDark ? AppColors.skyBright : AppColors.azure,
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                // 1. Comparison Cards
                Text('Side-by-Side Cards', style: textTheme.titleLarge),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = isDesktop
                        ? math.min(3, selectedFunds.length)
                        : (ResponsiveLayout.isMobile(context) ? 1 : 2);
                    const spacing = 14.0;
                    final itemWidth =
                        (constraints.maxWidth - spacing * (cols - 1)) / cols;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final fund in selectedFunds)
                          SizedBox(
                            width: itemWidth,
                            child: _ComparisonFundCard(fund: fund),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),

                // 2. Comparison Bar Chart
                Text('Visual Comparison Chart', style: textTheme.titleLarge),
                const SizedBox(height: 10),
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
                      const Wrap(
                        spacing: 16,
                        runSpacing: 6,
                        children: [
                          _ChartLegendDot(
                            color: AppColors.inflow,
                            label: 'Collected',
                          ),
                          _ChartLegendDot(
                            color: AppColors.outflow,
                            label: 'Expenses',
                          ),
                          _ChartLegendDot(
                            color: AppColors.azure,
                            label: 'Balance',
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 185,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final fund in selectedFunds)
                              Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 6),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            _BarSegment(
                                              fraction:
                                                  fund.collectedCents / maxMetric,
                                              color: AppColors.inflow,
                                            ),
                                            const SizedBox(width: 4),
                                            _BarSegment(
                                              fraction:
                                                  fund.expensesCents / maxMetric,
                                              color: AppColors.outflow,
                                            ),
                                            const SizedBox(width: 4),
                                            _BarSegment(
                                              fraction:
                                                  fund.balanceCents / maxMetric,
                                              color: isDark
                                                  ? AppColors.sky
                                                  : AppColors.azure,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        fund.name.split(' ').first,
                                        style: textTheme.labelSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Comparison Data Table
                Text('Comparison Table', style: textTheme.titleLarge),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: border),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingTextStyle: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.skyBright : AppColors.navy,
                      ),
                      columns: const [
                        DataColumn(label: Text('Fund')),
                        DataColumn(label: Text('Category')),
                        DataColumn(label: Text('Target'), numeric: true),
                        DataColumn(label: Text('Collected'), numeric: true),
                        DataColumn(label: Text('Expenses'), numeric: true),
                        DataColumn(label: Text('Balance'), numeric: true),
                        DataColumn(label: Text('Progress'), numeric: true),
                        DataColumn(label: Text('Members'), numeric: true),
                      ],
                      rows: [
                        for (final f in selectedFunds)
                          DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  f.name,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              DataCell(Text(f.category)),
                              DataCell(
                                Text(
                                  CurrencyFormatter.formatCents(f.targetCents),
                                ),
                              ),
                              DataCell(
                                Text(
                                  CurrencyFormatter.formatCents(
                                    f.collectedCents,
                                  ),
                                  style: const TextStyle(
                                    color: AppColors.inflow,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  CurrencyFormatter.formatCents(
                                    f.expensesCents,
                                  ),
                                  style: const TextStyle(
                                    color: AppColors.outflow,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  CurrencyFormatter.formatCents(f.balanceCents),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text('${(f.progress * 100).round()}%'),
                              ),
                              DataCell(Text('${f.memberCount}')),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ComparisonFundCard extends StatelessWidget {
  final ComparableFundData fund;

  const _ComparisonFundCard({required this.fund});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;
    final pct = (fund.progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.navyMid : AppColors.skyTint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  fund.category,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.skyBright : AppColors.azure,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '$pct%',
                style: textTheme.titleMedium?.copyWith(
                  color: isDark ? AppColors.skyBright : AppColors.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            fund.name,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyFormatter.formatCents(fund.balanceCents),
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: fund.progress,
              minHeight: 7,
              backgroundColor:
                  isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.azure),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'In: ${CurrencyFormatter.formatCents(fund.collectedCents)}',
                style: textTheme.labelSmall?.copyWith(color: AppColors.inflow),
              ),
              Text(
                'Out: ${CurrencyFormatter.formatCents(fund.expensesCents)}',
                style: textTheme.labelSmall?.copyWith(color: AppColors.outflow),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Target: ${CurrencyFormatter.formatCents(fund.targetCents)} • ${fund.memberCount} members',
            style: textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _BarSegment extends StatelessWidget {
  final double fraction;
  final Color color;

  const _BarSegment({required this.fraction, required this.color});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: fraction.clamp(0.06, 1.0),
      alignment: Alignment.bottomCenter,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        width: 14,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ),
    );
  }
}

class _ChartLegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _ChartLegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
