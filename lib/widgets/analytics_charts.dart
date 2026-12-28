import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/currency_formatter.dart';

class MonthlyCashflowPoint {
  final String label;
  final int inflowCents;
  final int expenseCents;

  const MonthlyCashflowPoint({
    required this.label,
    required this.inflowCents,
    required this.expenseCents,
  });
}

/// Interactive grouped bar chart comparing contributions vs expenses with
/// timeframe switching (3M / 6M / 1Y) and tap-to-inspect monthly tooltips.
class CashflowBarChartCard extends StatefulWidget {
  const CashflowBarChartCard({super.key});

  @override
  State<CashflowBarChartCard> createState() => _CashflowBarChartCardState();
}

class _CashflowBarChartCardState extends State<CashflowBarChartCard> {
  static const List<MonthlyCashflowPoint> _allData = [
    MonthlyCashflowPoint(label: 'Jan', inflowCents: 420000, expenseCents: 185000),
    MonthlyCashflowPoint(label: 'Feb', inflowCents: 510000, expenseCents: 210000),
    MonthlyCashflowPoint(label: 'Mar', inflowCents: 480000, expenseCents: 195000),
    MonthlyCashflowPoint(label: 'Apr', inflowCents: 630000, expenseCents: 270000),
    MonthlyCashflowPoint(label: 'May', inflowCents: 590000, expenseCents: 240000),
    MonthlyCashflowPoint(label: 'Jun', inflowCents: 680000, expenseCents: 260000),
    MonthlyCashflowPoint(label: 'Jul', inflowCents: 550000, expenseCents: 205000),
    MonthlyCashflowPoint(label: 'Aug', inflowCents: 610000, expenseCents: 220000),
    MonthlyCashflowPoint(label: 'Sep', inflowCents: 640000, expenseCents: 255000),
    MonthlyCashflowPoint(label: 'Oct', inflowCents: 720000, expenseCents: 290000),
    MonthlyCashflowPoint(label: 'Nov', inflowCents: 690000, expenseCents: 245000),
    MonthlyCashflowPoint(label: 'Dec', inflowCents: 840000, expenseCents: 315000),
  ];

  int _rangeCount = 6;
  int? _selectedIndex;

  List<MonthlyCashflowPoint> get _visiblePoints =>
      _allData.sublist(_allData.length - _rangeCount);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;
    final points = _visiblePoints;

    final maxValue = points.fold<int>(
      1,
      (prev, p) => math.max(prev, math.max(p.inflowCents, p.expenseCents)),
    );
    final selectedIdx =
        (_selectedIndex != null && _selectedIndex! < points.length)
            ? _selectedIndex!
            : points.length - 1;
    final activePoint = points[selectedIdx];
    final netCents = activePoint.inflowCents - activePoint.expenseCents;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cashflow Analytics', style: textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      'Tap any month to inspect contributions vs expenses.',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Wrap(
                spacing: 6,
                children: [
                  for (final option in const [
                    (3, '3M'),
                    (6, '6M'),
                    (12, '1Y'),
                  ])
                    ChoiceChip(
                      label: Text(option.$2),
                      selected: _rangeCount == option.$1,
                      onSelected: (_) {
                        setState(() {
                          _rangeCount = option.$1;
                          _selectedIndex = null;
                        });
                      },
                      visualDensity: VisualDensity.compact,
                      selectedColor: isDark ? AppColors.sky : AppColors.navy,
                      labelStyle: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _rangeCount == option.$1
                            ? (isDark ? AppColors.navyDeep : Colors.white)
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Interactive legend / selected month readout
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color:
                  isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Wrap(
              spacing: 16,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  activePoint.label,
                  style: textTheme.titleMedium?.copyWith(
                    color: isDark ? AppColors.skyBright : AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                _LegendMetric(
                  color: AppColors.inflow,
                  label: 'In',
                  value: CurrencyFormatter.formatCents(activePoint.inflowCents),
                ),
                _LegendMetric(
                  color: isDark ? AppColors.sky : AppColors.azure,
                  label: 'Out',
                  value: CurrencyFormatter.formatCents(activePoint.expenseCents),
                ),
                _LegendMetric(
                  color: isDark ? AppColors.skyBright : AppColors.navy,
                  label: 'Net',
                  value: CurrencyFormatter.formatCents(netCents, showSign: true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Grouped bars
          SizedBox(
            height: 170,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < points.length; i++)
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _selectedIndex = i),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  _AnimatedBar(
                                    fraction: points[i].inflowCents / maxValue,
                                    color: i == selectedIdx
                                        ? AppColors.inflow
                                        : AppColors.inflow.withAlpha(140),
                                    width: _rangeCount == 12 ? 6 : 11,
                                  ),
                                  const SizedBox(width: 3),
                                  _AnimatedBar(
                                    fraction: points[i].expenseCents / maxValue,
                                    color: i == selectedIdx
                                        ? (isDark
                                            ? AppColors.sky
                                            : AppColors.azure)
                                        : (isDark
                                            ? AppColors.sky.withAlpha(120)
                                            : AppColors.navy.withAlpha(120)),
                                    width: _rangeCount == 12 ? 6 : 11,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              points[i].label,
                              style: TextStyle(
                                fontSize: _rangeCount == 12 ? 10 : 11.5,
                                fontWeight: i == selectedIdx
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: i == selectedIdx
                                    ? (isDark
                                        ? AppColors.skyBright
                                        : AppColors.navy)
                                    : (isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary),
                              ),
                            ),
                          ],
                        ),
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

class _AnimatedBar extends StatelessWidget {
  final double fraction;
  final Color color;
  final double width;

  const _AnimatedBar({
    required this.fraction,
    required this.color,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: fraction.clamp(0.06, 1.0),
      alignment: Alignment.bottomCenter,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        width: width,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ),
    );
  }
}

class _LegendMetric extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _LegendMetric({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          '$label: $value',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class AllocationSlice {
  final String label;
  final int amountCents;
  final Color color;

  const AllocationSlice({
    required this.label,
    required this.amountCents,
    required this.color,
  });
}

/// Interactive expense allocation donut chart with tappable category legend.
class AllocationDonutChartCard extends StatefulWidget {
  const AllocationDonutChartCard({super.key});

  @override
  State<AllocationDonutChartCard> createState() =>
      _AllocationDonutChartCardState();
}

class _AllocationDonutChartCardState extends State<AllocationDonutChartCard> {
  static const List<AllocationSlice> _slices = [
    AllocationSlice(
      label: 'Infrastructure',
      amountCents: 560000,
      color: AppColors.navy,
    ),
    AllocationSlice(
      label: 'Education',
      amountCents: 440000,
      color: AppColors.azure,
    ),
    AllocationSlice(
      label: 'Relief',
      amountCents: 315000,
      color: AppColors.sky,
    ),
  ];

  int _activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;

    final total = _slices.fold<int>(0, (sum, s) => sum + s.amountCents);
    final active = _slices[_activeIndex];
    final pct = ((active.amountCents / total) * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Expense Breakdown', style: textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(
            'Tap a category below to highlight its share.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 18),
          Center(
            child: SizedBox(
              width: 170,
              height: 170,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(170, 170),
                    painter: _DonutChartPainter(
                      slices: _slices,
                      total: total,
                      activeIndex: _activeIndex,
                      trackColor: isDark
                          ? AppColors.darkSurfaceAlt
                          : AppColors.lightSurfaceAlt,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$pct%',
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        active.label,
                        style: textTheme.labelSmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < _slices.length; i++) ...[
            InkWell(
              onTap: () => setState(() => _activeIndex = i),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: i == _activeIndex
                      ? (isDark
                          ? AppColors.darkSurfaceAlt
                          : AppColors.lightSurfaceAlt)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: _slices[i].color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _slices[i].label,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: i == _activeIndex
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatCents(_slices[i].amountCents),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (i < _slices.length - 1) const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<AllocationSlice> slices;
  final int total;
  final int activeIndex;
  final Color trackColor;

  _DonutChartPainter({
    required this.slices,
    required this.total,
    required this.activeIndex,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - 26) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20;
    canvas.drawCircle(center, radius, trackPaint);

    var startAngle = -math.pi / 2;
    const gap = 0.06;
    for (var i = 0; i < slices.length; i++) {
      final sweep = (slices[i].amountCents / total) * (2 * math.pi);
      final paint = Paint()
        ..color = slices[i].color
        ..style = PaintingStyle.stroke
        ..strokeWidth = i == activeIndex ? 24 : 18
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        rect,
        startAngle + gap / 2,
        math.max(0.01, sweep - gap),
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.activeIndex != activeIndex || oldDelegate.total != total;
}
