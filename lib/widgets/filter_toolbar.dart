import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import 'responsive_layout.dart';

enum DateFilterRange { all, today, last7Days, last30Days, thisYear }

enum FundoraSortOption { newest, oldest, amountHigh, amountLow, titleAZ }

extension DateFilterRangeExt on DateFilterRange {
  String get label => switch (this) {
        DateFilterRange.all => 'All Dates',
        DateFilterRange.today => 'Today',
        DateFilterRange.last7Days => 'Last 7 Days',
        DateFilterRange.last30Days => 'Last 30 Days',
        DateFilterRange.thisYear => 'This Year',
      };

  bool matches(DateTime date, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final diffDays = ref.difference(date).inDays;
    return switch (this) {
      DateFilterRange.all => true,
      DateFilterRange.today =>
        date.year == ref.year && date.month == ref.month && date.day == ref.day,
      DateFilterRange.last7Days => diffDays >= 0 && diffDays <= 7,
      DateFilterRange.last30Days => diffDays >= 0 && diffDays <= 30,
      DateFilterRange.thisYear => date.year == ref.year,
    };
  }
}

extension FundoraSortOptionExt on FundoraSortOption {
  String get label => switch (this) {
        FundoraSortOption.newest => 'Newest first',
        FundoraSortOption.oldest => 'Oldest first',
        FundoraSortOption.amountHigh => 'Amount: High → Low',
        FundoraSortOption.amountLow => 'Amount: Low → High',
        FundoraSortOption.titleAZ => 'Title: A → Z',
      };
}

/// Reusable responsive toolbar with search, date range filter, sorting, and
/// category chips shared across Fundora modules.
class FilterToolbar extends StatelessWidget {
  final String searchHint;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final DateFilterRange dateRange;
  final ValueChanged<DateFilterRange> onDateRangeChanged;
  final FundoraSortOption sortOption;
  final ValueChanged<FundoraSortOption> onSortChanged;
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onReset;

  const FilterToolbar({
    super.key,
    required this.searchHint,
    required this.query,
    required this.onQueryChanged,
    required this.dateRange,
    required this.onDateRangeChanged,
    required this.sortOption,
    required this.onSortChanged,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.onReset,
  });

  bool get _hasActiveFilters =>
      query.isNotEmpty ||
      dateRange != DateFilterRange.all ||
      sortOption != FundoraSortOption.newest ||
      selectedCategory != categories.first;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = !ResponsiveLayout.isMobile(context);
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final searchField = TextFormField(
      initialValue: query,
      onChanged: onQueryChanged,
      decoration: InputDecoration(
        hintText: searchHint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: () => onQueryChanged(''),
              ),
      ),
    );

    final dateDropdown = DropdownButtonFormField<DateFilterRange>(
      value: dateRange,
      decoration: const InputDecoration(
        labelText: 'Date Range',
        prefixIcon: Icon(Icons.calendar_today_outlined, size: 18),
      ),
      items: [
        for (final r in DateFilterRange.values)
          DropdownMenuItem(value: r, child: Text(r.label)),
      ],
      onChanged: (v) {
        if (v != null) onDateRangeChanged(v);
      },
    );

    final sortDropdown = DropdownButtonFormField<FundoraSortOption>(
      value: sortOption,
      decoration: const InputDecoration(
        labelText: 'Sort By',
        prefixIcon: Icon(Icons.sort_rounded, size: 18),
      ),
      items: [
        for (final s in FundoraSortOption.values)
          DropdownMenuItem(
            value: s,
            child: Text(s.label, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) {
        if (v != null) onSortChanged(v);
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isWide)
          Row(
            children: [
              Expanded(flex: 5, child: searchField),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: dateDropdown),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: sortDropdown),
            ],
          )
        else ...[
          searchField,
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: dateDropdown),
              const SizedBox(width: 10),
              Expanded(child: sortDropdown),
            ],
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    final selected = selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) => onCategoryChanged(cat),
                      selectedColor: isDark ? AppColors.sky : AppColors.navy,
                      backgroundColor: surface,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? (isDark ? AppColors.navyDeep : Colors.white)
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                      ),
                      side: BorderSide(
                        color: selected ? Colors.transparent : border,
                      ),
                    );
                  },
                ),
              ),
            ),
            if (_hasActiveFilters) ...[
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Reset'),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
