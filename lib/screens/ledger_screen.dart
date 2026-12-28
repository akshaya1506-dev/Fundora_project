import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/date_formatter.dart';
import '../database/seed_data.dart';
import '../models/fund_transaction.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/verification_badge.dart';

enum _SortOption { newest, oldest, amountHigh, amountLow }

/// Unified Transactions page showing all contributions and expenses with
/// search, sorting, category/type filters, status filter, and detail inspection.
class LedgerScreen extends StatefulWidget {
  final String initialFilter;
  final String title;
  final String subtitle;

  const LedgerScreen({
    super.key,
    this.initialFilter = 'All',
    this.title = 'Transactions',
    this.subtitle = 'Every contribution and expense is hash-linked and verified.',
  });

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  late String _selectedFilter;
  String _statusFilter = 'All Status';
  String _query = '';
  _SortOption _sortOption = _SortOption.newest;

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.initialFilter;
  }

  static const List<String> _filters = [
    'All',
    'Contributions',
    'Expenses',
    'Dues',
    'Grants',
    'Infrastructure',
    'Relief',
    'Education',
  ];

  static const List<String> _statusFilters = [
    'All Status',
    'Verified',
    'Pending',
    'Flagged',
  ];

  String _sortLabel(_SortOption option) => switch (option) {
        _SortOption.newest => 'Newest first',
        _SortOption.oldest => 'Oldest first',
        _SortOption.amountHigh => 'Amount: High → Low',
        _SortOption.amountLow => 'Amount: Low → High',
      };

  void _openTransactionDetails(FundTransaction tx) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isInflow = tx.type == TransactionType.contribution;
    final textTheme = Theme.of(context).textTheme;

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
              Expanded(child: Text(tx.title)),
              VerificationBadge(status: tx.status, compact: true),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  CurrencyFormatter.formatCents(
                    isInflow ? tx.amountCents : -tx.amountCents,
                    showSign: isInflow,
                  ),
                  style: textTheme.displaySmall?.copyWith(
                    fontSize: 28,
                    color: isInflow ? AppColors.inflow : AppColors.outflow,
                  ),
                ),
                const SizedBox(height: 12),
                _TxDetailLine(label: 'Transaction ID', value: tx.id),
                _TxDetailLine(
                  label: 'Type',
                  value: isInflow ? 'Contribution' : 'Expense',
                ),
                _TxDetailLine(label: 'Category', value: tx.category),
                _TxDetailLine(label: 'Recorded By', value: tx.actorName),
                _TxDetailLine(label: 'Receipt Ref', value: tx.receiptRef),
                _TxDetailLine(
                  label: 'Date',
                  value: DateFormatter.shortDate(tx.createdAt),
                ),
                _TxDetailLine(label: 'Previous Hash', value: tx.prevHash),
                _TxDetailLine(label: 'Entry Hash', value: tx.entryHash),
                const SizedBox(height: 10),
                Text('Description', style: textTheme.labelSmall),
                const SizedBox(height: 3),
                Text(tx.description, style: textTheme.bodySmall),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: tx.receiptRef));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text('Copied reference: ${tx.receiptRef}'),
                  ),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: const Text('Copy Ref'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: isDark ? AppColors.sky : AppColors.navy,
                foregroundColor: isDark ? AppColors.navyDeep : Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = !ResponsiveLayout.isMobile(context);
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;

    final filtered = SeedData.transactions.where((tx) {
      final matchesFilter = switch (_selectedFilter) {
        'All' => true,
        'Contributions' => tx.type == TransactionType.contribution,
        'Expenses' => tx.type == TransactionType.expense,
        _ => tx.category == _selectedFilter,
      };
      final matchesStatus = switch (_statusFilter) {
        'All Status' => true,
        'Verified' => tx.status == VerificationStatus.verified,
        'Pending' => tx.status == VerificationStatus.pending,
        'Flagged' => tx.status == VerificationStatus.flagged,
        _ => true,
      };
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          tx.title.toLowerCase().contains(q) ||
          tx.receiptRef.toLowerCase().contains(q) ||
          tx.actorName.toLowerCase().contains(q) ||
          tx.category.toLowerCase().contains(q) ||
          tx.entryHash.toLowerCase().contains(q);
      return matchesFilter && matchesStatus && matchesQuery;
    }).toList();

    filtered.sort((a, b) => switch (_sortOption) {
          _SortOption.newest => b.createdAt.compareTo(a.createdAt),
          _SortOption.oldest => a.createdAt.compareTo(b.createdAt),
          _SortOption.amountHigh => b.amountCents.compareTo(a.amountCents),
          _SortOption.amountLow => a.amountCents.compareTo(b.amountCents),
        });

    final totalIn = filtered
        .where((t) => t.type == TransactionType.contribution)
        .fold<int>(0, (s, t) => s + t.amountCents);
    final totalOut = filtered
        .where((t) => t.type == TransactionType.expense)
        .fold<int>(0, (s, t) => s + t.amountCents);

    return SafeArea(
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text(widget.title, style: textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(widget.subtitle, style: textTheme.bodySmall),
            const SizedBox(height: 14),

            // Search + Sort & Status controls
            if (isWide)
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: TextField(
                      onChanged: (value) => setState(() => _query = value),
                      decoration: const InputDecoration(
                        hintText:
                            'Search title, receipt ID, member, or hash...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<_SortOption>(
                      value: _sortOption,
                      decoration: const InputDecoration(
                        labelText: 'Sort by',
                        prefixIcon: Icon(Icons.sort_rounded),
                      ),
                      items: [
                        for (final opt in _SortOption.values)
                          DropdownMenuItem(
                            value: opt,
                            child: Text(_sortLabel(opt)),
                          ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _sortOption = val);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      value: _statusFilter,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        prefixIcon: Icon(Icons.verified_outlined),
                      ),
                      items: [
                        for (final st in _statusFilters)
                          DropdownMenuItem(value: st, child: Text(st)),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _statusFilter = val);
                      },
                    ),
                  ),
                ],
              )
            else ...[
              TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Search title, receipt ID, member, or hash...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<_SortOption>(
                      value: _sortOption,
                      decoration: const InputDecoration(
                        labelText: 'Sort',
                        prefixIcon: Icon(Icons.sort_rounded, size: 18),
                      ),
                      items: [
                        for (final opt in _SortOption.values)
                          DropdownMenuItem(
                            value: opt,
                            child: Text(
                              _sortLabel(opt),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _sortOption = val);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _statusFilter,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        prefixIcon: Icon(Icons.verified_outlined, size: 18),
                      ),
                      items: [
                        for (final st in _statusFilters)
                          DropdownMenuItem(value: st, child: Text(st)),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _statusFilter = val);
                      },
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),

            // Category / Type filter chips
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = _selectedFilter == filter;
                  return ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (_) =>
                        setState(() => _selectedFilter = filter),
                    selectedColor: isDark ? AppColors.sky : AppColors.navy,
                    backgroundColor: surface,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? (isDark ? AppColors.navyDeep : Colors.white)
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary),
                    ),
                    side: BorderSide(
                      color: isSelected ? Colors.transparent : border,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Filtered totals bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: border),
              ),
              child: Wrap(
                spacing: 18,
                runSpacing: 6,
                children: [
                  Text(
                    '${filtered.length} matching',
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'In: ${CurrencyFormatter.formatCents(totalIn)}',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.inflow,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Out: ${CurrencyFormatter.formatCents(totalOut)}',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.outflow,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Net: ${CurrencyFormatter.formatCents(totalIn - totalOut, showSign: true)}',
                    style: textTheme.labelSmall?.copyWith(
                      color: isDark ? AppColors.skyBright : AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Transactions list / grid
            Expanded(
              child: filtered.isEmpty
                  ? const EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No matching transactions',
                      subtitle:
                          'Try clearing your search or adjusting sort and filter options.',
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 2, bottom: 24),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          if (!isWide) {
                            return Column(
                              children: [
                                for (final tx in filtered) ...[
                                  _LedgerTile(
                                    tx: tx,
                                    onTap: () => _openTransactionDetails(tx),
                                  ),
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
                              for (final tx in filtered)
                                SizedBox(
                                  width: itemWidth,
                                  child: _LedgerTile(
                                    tx: tx,
                                    onTap: () => _openTransactionDetails(tx),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LedgerTile extends StatelessWidget {
  final FundTransaction tx;
  final VoidCallback onTap;

  const _LedgerTile({required this.tx, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isInflow = tx.type == TransactionType.contribution;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isInflow
                          ? (isDark
                              ? AppColors.inflowBgDark
                              : AppColors.inflowBgLight)
                          : (isDark
                              ? const Color(0xFF103052)
                              : AppColors.skyTint),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      isInflow
                          ? Icons.south_west_rounded
                          : Icons.north_east_rounded,
                      size: 18,
                      color: isInflow
                          ? AppColors.inflow
                          : (isDark ? AppColors.skyBright : AppColors.azure),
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
                        const SizedBox(height: 2),
                        Text(
                          '${tx.actorName}  •  ${DateFormatter.shortDate(tx.createdAt)}',
                          style: textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    CurrencyFormatter.formatCents(
                      isInflow ? tx.amountCents : -tx.amountCents,
                      showSign: isInflow,
                    ),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isInflow
                          ? AppColors.inflow
                          : (isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.navy),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(height: 1, color: border),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.receipt_outlined,
                    size: 14,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                  const SizedBox(width: 5),
                  Text(tx.receiptRef, style: textTheme.labelSmall),
                  const SizedBox(width: 12),
                  Icon(
                    Icons.tag_rounded,
                    size: 14,
                    color: isDark ? AppColors.sky : AppColors.azure,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      tx.entryHash,
                      style: textTheme.labelSmall?.copyWith(
                        color: isDark ? AppColors.skyBright : AppColors.azure,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  VerificationBadge(status: tx.status, compact: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TxDetailLine extends StatelessWidget {
  final String label;
  final String value;

  const _TxDetailLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(label, style: textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
