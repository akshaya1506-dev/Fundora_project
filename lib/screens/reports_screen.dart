import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/date_formatter.dart';
import '../database/seed_data.dart';
import '../models/fund_transaction.dart';
import '../widgets/analytics_charts.dart';
import '../widgets/responsive_layout.dart';

/// Reports & Analytics screen with Monthly, Contributions, and Expense report
/// tabs, ledger integrity verification, interactive charts, and CSV/PDF export.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedTab = 'Monthly';

  static const List<String> _tabs = [
    'Monthly',
    'Contributions',
    'Expenses',
  ];

  static const List<(String, int, int)> _monthlyRows = [
    ('December 2026', 840000, 315000),
    ('November 2026', 690000, 245000),
    ('October 2026', 720000, 290000),
    ('September 2026', 640000, 255000),
    ('August 2026', 610000, 220000),
    ('July 2026', 550000, 205000),
  ];

  String _buildCsvContent() {
    final buffer = StringBuffer();
    if (_selectedTab == 'Monthly') {
      buffer.writeln('Month,Contributions,Expenses,Net');
      for (final row in _monthlyRows) {
        final net = row.$2 - row.$3;
        buffer.writeln(
          '"${row.$1}",${(row.$2 / 100).toStringAsFixed(2)},'
          '${(row.$3 / 100).toStringAsFixed(2)},'
          '${(net / 100).toStringAsFixed(2)}',
        );
      }
    } else {
      final isContrib = _selectedTab == 'Contributions';
      buffer.writeln('ID,Title,Category,Actor,Date,Amount,ReceiptRef,Hash');
      final entries = SeedData.transactions.where(
        (t) => isContrib
            ? t.type == TransactionType.contribution
            : t.type == TransactionType.expense,
      );
      for (final tx in entries) {
        buffer.writeln(
          '${tx.id},"${tx.title}",${tx.category},"${tx.actorName}",'
          '${DateFormatter.shortDate(tx.createdAt)},'
          '${(tx.amountCents / 100).toStringAsFixed(2)},'
          '${tx.receiptRef},${tx.entryHash}',
        );
      }
    }
    return buffer.toString();
  }

  void _showExportDialog({required String format}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final csv = _buildCsvContent();
    final isPdf = format == 'PDF';

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor:
              isDark ? AppColors.darkSurface : AppColors.lightSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Row(
            children: [
              Icon(
                isPdf
                    ? Icons.picture_as_pdf_rounded
                    : Icons.table_chart_rounded,
                color: isDark ? AppColors.skyBright : AppColors.azure,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text('Export $_selectedTab Report ($format)')),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPdf
                      ? 'Formatted transparency report ready for printing or PDF generation via the C++ backend.'
                      : 'Copy or save the generated CSV data below.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkBackground
                        : AppColors.lightSurfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SelectableText(
                    isPdf
                        ? 'FUNDORA — $_selectedTab REPORT\n'
                            'Fund: ${SeedData.fund.name}\n'
                            'Head Hash: ${SeedData.latestAudit.headHash}\n'
                            'Generated: ${DateFormatter.shortDate(DateTime.now())}\n\n'
                            '$csv'
                        : csv,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: csv));
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text(
                      '$_selectedTab report ($format) copied to clipboard.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: const Text('Copy Data'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: isDark ? AppColors.sky : AppColors.navy,
                foregroundColor: isDark ? AppColors.navyDeep : Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;
    final audit = SeedData.latestAudit;

    final filteredTx = SeedData.transactions.where((t) {
      if (_selectedTab == 'Contributions') {
        return t.type == TransactionType.contribution;
      }
      if (_selectedTab == 'Expenses') {
        return t.type == TransactionType.expense;
      }
      return true;
    }).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 16, bottom: 28),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header + CSV / PDF export buttons
              Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reports & Analytics',
                        style: textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Monthly summaries, contribution & expense reports, and CSV/PDF export.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _showExportDialog(format: 'CSV'),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        icon: const Icon(Icons.table_chart_outlined, size: 18),
                        label: const Text('Export CSV'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: () => _showExportDialog(format: 'PDF'),
                        style: FilledButton.styleFrom(
                          backgroundColor:
                              isDark ? AppColors.sky : AppColors.navy,
                          foregroundColor:
                              isDark ? AppColors.navyDeep : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        icon: const Icon(
                          Icons.picture_as_pdf_outlined,
                          size: 18,
                        ),
                        label: const Text('Export PDF'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Integrity verification banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.heroCardGradient,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0x28FFFFFF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.verified_user_rounded,
                        color: AppColors.skyBright,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            audit.isValid
                                ? 'Ledger Integrity Verified'
                                : 'Integrity Warning',
                            style: textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${audit.checkedEntries} chained entries checked  •  Head hash: ${audit.headHash}',
                            style: textTheme.bodySmall?.copyWith(
                              color: const Color(0xFFD6EAFF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Report category tabs
              Wrap(
                spacing: 8,
                children: [
                  for (final tab in _tabs)
                    ChoiceChip(
                      label: Text(tab),
                      selected: _selectedTab == tab,
                      onSelected: (_) => setState(() => _selectedTab = tab),
                      selectedColor: isDark ? AppColors.sky : AppColors.navy,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _selectedTab == tab
                            ? (isDark ? AppColors.navyDeep : Colors.white)
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // Interactive charts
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
              const SizedBox(height: 22),

              // Report Data Table
              Text(
                '$_selectedTab Breakdown',
                style: textTheme.titleLarge,
              ),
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
                  child: _selectedTab == 'Monthly'
                      ? DataTable(
                          headingTextStyle: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.skyBright : AppColors.navy,
                          ),
                          columns: const [
                            DataColumn(label: Text('Month')),
                            DataColumn(
                              label: Text('Contributions'),
                              numeric: true,
                            ),
                            DataColumn(label: Text('Expenses'), numeric: true),
                            DataColumn(label: Text('Net'), numeric: true),
                          ],
                          rows: [
                            for (final row in _monthlyRows)
                              DataRow(
                                cells: [
                                  DataCell(Text(row.$1)),
                                  DataCell(
                                    Text(
                                      CurrencyFormatter.formatCents(row.$2),
                                      style: const TextStyle(
                                        color: AppColors.inflow,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      CurrencyFormatter.formatCents(row.$3),
                                      style: const TextStyle(
                                        color: AppColors.outflow,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      CurrencyFormatter.formatCents(
                                        row.$2 - row.$3,
                                        showSign: true,
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        )
                      : DataTable(
                          headingTextStyle: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.skyBright : AppColors.navy,
                          ),
                          columns: const [
                            DataColumn(label: Text('ID')),
                            DataColumn(label: Text('Title')),
                            DataColumn(label: Text('Category')),
                            DataColumn(label: Text('Actor')),
                            DataColumn(label: Text('Date')),
                            DataColumn(label: Text('Amount'), numeric: true),
                          ],
                          rows: [
                            for (final tx in filteredTx)
                              DataRow(
                                cells: [
                                  DataCell(Text(tx.id)),
                                  DataCell(Text(tx.title)),
                                  DataCell(Text(tx.category)),
                                  DataCell(Text(tx.actorName)),
                                  DataCell(
                                    Text(DateFormatter.shortDate(tx.createdAt)),
                                  ),
                                  DataCell(
                                    Text(
                                      CurrencyFormatter.formatCents(
                                        tx.amountCents,
                                      ),
                                      style: TextStyle(
                                        color: tx.type ==
                                                TransactionType.contribution
                                            ? AppColors.inflow
                                            : AppColors.outflow,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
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
    );
  }
}
