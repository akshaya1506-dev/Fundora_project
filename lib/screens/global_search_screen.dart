import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/date_formatter.dart';
import '../database/seed_data.dart';
import '../models/fund_transaction.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_toolbar.dart';
import '../widgets/responsive_layout.dart';

class _SearchItem {
  final String module;
  final String title;
  final String subtitle;
  final String category;
  final DateTime date;
  final int amountCents;
  final IconData icon;
  final Color color;

  const _SearchItem({
    required this.module,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.date,
    required this.amountCents,
    required this.icon,
    required this.color,
  });
}

/// Cross-module Global Search page querying Funds, Contributions, Expenses,
/// Transactions, Proposals, and Notifications with date, category, and sorting.
class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  String _query = '';
  DateFilterRange _dateRange = DateFilterRange.all;
  FundoraSortOption _sortOption = FundoraSortOption.newest;
  String _selectedCategory = 'All';

  static const List<String> _categories = [
    'All',
    'Funds',
    'Contributions',
    'Expenses',
    'Proposals',
    'Notifications',
  ];

  late final List<_SearchItem> _index = [
    _SearchItem(
      module: 'Funds',
      title: SeedData.fund.name,
      subtitle: SeedData.fund.description,
      category: 'Funds',
      date: DateTime(2026, 12, 24),
      amountCents: SeedData.fund.balanceCents,
      icon: Icons.account_balance_wallet_rounded,
      color: AppColors.azure,
    ),
    _SearchItem(
      module: 'Funds',
      title: 'Emergency Relief Reserve',
      subtitle: 'Dedicated rapid-response pool for community hardship support.',
      category: 'Funds',
      date: DateTime(2026, 12, 18),
      amountCents: 1250000,
      icon: Icons.account_balance_wallet_rounded,
      color: AppColors.azure,
    ),
    for (final tx in SeedData.transactions)
      _SearchItem(
        module: tx.type == TransactionType.contribution
            ? 'Contributions'
            : 'Expenses',
        title: tx.title,
        subtitle: '${tx.actorName} • ${tx.receiptRef} • #${tx.entryHash}',
        category: tx.type == TransactionType.contribution
            ? 'Contributions'
            : 'Expenses',
        date: tx.createdAt,
        amountCents: tx.type == TransactionType.contribution
            ? tx.amountCents
            : -tx.amountCents,
        icon: tx.type == TransactionType.contribution
            ? Icons.south_west_rounded
            : Icons.north_east_rounded,
        color: tx.type == TransactionType.contribution
            ? AppColors.inflow
            : AppColors.outflow,
      ),
    for (final p in SeedData.proposals)
      _SearchItem(
        module: 'Proposals',
        title: p.title,
        subtitle: 'Proposed by ${p.proposerName} • ${p.approvals} approvals',
        category: 'Proposals',
        date: p.deadline,
        amountCents: p.requestedAmountCents,
        icon: Icons.how_to_vote_rounded,
        color: AppColors.warning,
      ),
    _SearchItem(
      module: 'Notifications',
      title: 'Quarterly Transparency Review',
      subtitle: 'Town hall meeting scheduled for January 10 at 6:00 PM.',
      category: 'Notifications',
      date: DateTime(2026, 12, 23),
      amountCents: 0,
      icon: Icons.campaign_rounded,
      color: AppColors.sky,
    ),
  ];

  void _resetFilters() {
    setState(() {
      _query = '';
      _dateRange = DateFilterRange.all;
      _sortOption = FundoraSortOption.newest;
      _selectedCategory = 'All';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;

    final results = _index.where((item) {
      final matchesCat =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      final matchesDate = _dateRange.matches(item.date);
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q) ||
          item.module.toLowerCase().contains(q);
      return matchesCat && matchesDate && matchesQuery;
    }).toList();

    results.sort((a, b) => switch (_sortOption) {
          FundoraSortOption.newest => b.date.compareTo(a.date),
          FundoraSortOption.oldest => a.date.compareTo(b.date),
          FundoraSortOption.amountHigh =>
            b.amountCents.abs().compareTo(a.amountCents.abs()),
          FundoraSortOption.amountLow =>
            a.amountCents.abs().compareTo(b.amountCents.abs()),
          FundoraSortOption.titleAZ => a.title.compareTo(b.title),
        });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Global Search'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 12, bottom: 28),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Search across Funds, Contributions, Expenses, Proposals, and Notifications.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                FilterToolbar(
                  key: ValueKey('global_$_query$_dateRange$_sortOption$_selectedCategory'),
                  searchHint: 'Search anything in Fundora...',
                  query: _query,
                  onQueryChanged: (v) => setState(() => _query = v),
                  dateRange: _dateRange,
                  onDateRangeChanged: (v) => setState(() => _dateRange = v),
                  sortOption: _sortOption,
                  onSortChanged: (v) => setState(() => _sortOption = v),
                  categories: _categories,
                  selectedCategory: _selectedCategory,
                  onCategoryChanged: (v) =>
                      setState(() => _selectedCategory = v),
                  onReset: _resetFilters,
                ),
                const SizedBox(height: 14),
                Text(
                  '${results.length} results found',
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                if (results.isEmpty)
                  const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching records',
                    subtitle: 'Try a different keyword or clear your filters.',
                  )
                else
                  for (final item in results) ...[
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: item.color.withAlpha(28),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(item.icon, size: 19, color: item.color),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    Text(
                                      item.module,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: item.color,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      DateFormatter.shortDate(item.date),
                                      style: textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(item.title, style: textTheme.titleMedium),
                                Text(
                                  item.subtitle,
                                  style: textTheme.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          if (item.amountCents != 0) ...[
                            const SizedBox(width: 10),
                            Text(
                              CurrencyFormatter.formatCents(
                                item.amountCents,
                                showSign: item.amountCents > 0,
                              ),
                              style: textTheme.titleMedium?.copyWith(
                                color: item.amountCents > 0
                                    ? AppColors.inflow
                                    : AppColors.outflow,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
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
