import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../database/seed_data.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_layout.dart';
import 'fund_comparison_screen.dart';
import 'fund_detail_screen.dart';

class _ManagedFund {
  final String id;
  String name;
  String description;
  String category;
  int balanceCents;
  int goalCents;
  int memberCount;
  bool isArchived;
  bool isFeatured;
  final DateTime createdAt;

  _ManagedFund({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.balanceCents,
    required this.goalCents,
    required this.memberCount,
    required this.createdAt,
    this.isArchived = false,
    this.isFeatured = false,
  });

  double get goalProgress {
    if (goalCents <= 0) return 0;
    final ratio = balanceCents / goalCents;
    return ratio > 1.0 ? 1.0 : ratio;
  }
}

/// Interactive Community Funds page supporting Add, View, Edit, Archive/Restore,
/// search, status filtering, and per-fund management options.
class FundsScreen extends StatefulWidget {
  const FundsScreen({super.key});

  @override
  State<FundsScreen> createState() => _FundsScreenState();
}

class _FundsScreenState extends State<FundsScreen> {
  String _statusFilter = 'Active';
  String _query = '';
  int _nextIdNumber = 4;

  late final List<_ManagedFund> _funds = [
    _ManagedFund(
      id: SeedData.fund.id,
      name: SeedData.fund.name,
      description: SeedData.fund.description,
      category: 'General',
      balanceCents: SeedData.fund.balanceCents,
      goalCents: 6000000,
      memberCount: SeedData.fund.memberCount,
      createdAt: DateTime(2026, 1, 15),
      isFeatured: true,
    ),
    _ManagedFund(
      id: 'fund-relief-02',
      name: 'Emergency Relief Reserve',
      description:
          'Dedicated rapid-response pool for community hardship support.',
      category: 'Relief',
      balanceCents: 1250000,
      goalCents: 2000000,
      memberCount: 184,
      createdAt: DateTime(2026, 3, 2),
    ),
    _ManagedFund(
      id: 'fund-youth-03',
      name: 'Neighborhood Youth Fund',
      description:
          'Supports coding workshops, scholarships, and library equipment.',
      category: 'Education',
      balanceCents: 840000,
      goalCents: 1200000,
      memberCount: 142,
      createdAt: DateTime(2026, 5, 19),
    ),
  ];

  static const List<String> _categories = [
    'General',
    'Infrastructure',
    'Relief',
    'Education',
    'Health',
    'Events',
  ];

  Future<void> _openFundFormDialog({_ManagedFund? existing}) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final balanceCtrl = TextEditingController(
      text: existing != null
          ? (existing.balanceCents / 100).toStringAsFixed(2)
          : '',
    );
    final goalCtrl = TextEditingController(
      text:
          existing != null ? (existing.goalCents / 100).toStringAsFixed(2) : '',
    );
    var selectedCategory = existing?.category ?? _categories.first;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor:
                  isDark ? AppColors.darkSurface : AppColors.lightSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: Text(existing == null ? 'Add Community Fund' : 'Edit Fund'),
              content: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Fund Name',
                            prefixIcon: Icon(
                              Icons.account_balance_wallet_outlined,
                            ),
                          ),
                          validator: (v) {
                            final t = v?.trim() ?? '';
                            if (t.isEmpty) return 'Enter a fund name';
                            if (t.length < 3) {
                              return 'Name must be at least 3 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: descCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            prefixIcon: Icon(Icons.notes_rounded),
                          ),
                          validator: (v) {
                            if ((v?.trim() ?? '').isEmpty) {
                              return 'Enter a short description';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            prefixIcon: Icon(Icons.category_outlined),
                          ),
                          items: [
                            for (final cat in _categories)
                              DropdownMenuItem(value: cat, child: Text(cat)),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => selectedCategory = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: balanceCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Opening / Current Balance (\$)',
                            prefixIcon: Icon(Icons.attach_money_rounded),
                          ),
                          validator: (v) {
                            final parsed = double.tryParse(v?.trim() ?? '');
                            if (parsed == null || parsed < 0) {
                              return 'Enter a valid amount';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: goalCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Target Goal (\$)',
                            prefixIcon: Icon(Icons.flag_outlined),
                          ),
                          validator: (v) {
                            final parsed = double.tryParse(v?.trim() ?? '');
                            if (parsed == null || parsed <= 0) {
                              return 'Enter a target greater than 0';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: isDark ? AppColors.sky : AppColors.navy,
                    foregroundColor:
                        isDark ? AppColors.navyDeep : Colors.white,
                  ),
                  onPressed: () {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    final balanceCents =
                        (double.parse(balanceCtrl.text.trim()) * 100).round();
                    final goalCents =
                        (double.parse(goalCtrl.text.trim()) * 100).round();

                    setState(() {
                      if (existing == null) {
                        _funds.insert(
                          0,
                          _ManagedFund(
                            id: 'fund-custom-0${_nextIdNumber++}',
                            name: nameCtrl.text.trim(),
                            description: descCtrl.text.trim(),
                            category: selectedCategory,
                            balanceCents: balanceCents,
                            goalCents: goalCents,
                            memberCount: 1,
                            createdAt: DateTime.now(),
                          ),
                        );
                      } else {
                        existing
                          ..name = nameCtrl.text.trim()
                          ..description = descCtrl.text.trim()
                          ..category = selectedCategory
                          ..balanceCents = balanceCents
                          ..goalCents = goalCents;
                      }
                    });
                    Navigator.of(dialogContext).pop();
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(
                          existing == null
                              ? 'Fund created successfully.'
                              : 'Fund updated successfully.',
                        ),
                      ),
                    );
                  },
                  child: Text(existing == null ? 'Create Fund' : 'Save Changes'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(() {
      nameCtrl.dispose();
      descCtrl.dispose();
      balanceCtrl.dispose();
      goalCtrl.dispose();
    });
  }

  void _openFundDetails(_ManagedFund fund) {
    final collectedCents = fund.isFeatured
        ? SeedData.fund.totalInflowCents
        : fund.balanceCents + 240000;
    final expensesCents = fund.isFeatured
        ? SeedData.fund.totalOutflowCents
        : 240000;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FundDetailScreen(
          id: fund.id,
          name: fund.name,
          description: fund.description,
          category: fund.category,
          targetAmountCents: fund.goalCents,
          collectedAmountCents: collectedCents,
          expensesCents: expensesCents,
          balanceCents: fund.balanceCents,
          memberCount: fund.memberCount,
          createdAt: fund.createdAt,
          isArchived: fund.isArchived,
          onEdit: () => _openFundFormDialog(existing: fund),
          onToggleArchive: () => _toggleArchive(fund),
        ),
      ),
    );
  }

  Future<void> _toggleArchive(_ManagedFund fund) async {
    final willArchive = !fund.isArchived;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(willArchive ? 'Archive Fund?' : 'Restore Fund?'),
          content: Text(
            willArchive
                ? '"${fund.name}" will move to the Archived tab. You can restore it anytime.'
                : '"${fund.name}" will be restored to Active funds.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(willArchive ? 'Archive' : 'Restore'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() => fund.isArchived = willArchive);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            willArchive
                ? '${fund.name} archived.'
                : '${fund.name} restored.',
          ),
        ),
      );
    }
  }

  void _copyFundId(_ManagedFund fund) {
    Clipboard.setData(ClipboardData(text: fund.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Copied Fund ID: ${fund.id}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = !ResponsiveLayout.isMobile(context);
    final textTheme = Theme.of(context).textTheme;

    final filtered = _funds.where((fund) {
      final matchesStatus = switch (_statusFilter) {
        'Active' => !fund.isArchived,
        'Archived' => fund.isArchived,
        _ => true,
      };
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          fund.name.toLowerCase().contains(q) ||
          fund.category.toLowerCase().contains(q) ||
          fund.id.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 16, bottom: 28),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header + Add Fund CTA
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Community Funds', style: textTheme.headlineMedium),
                        const SizedBox(height: 3),
                        Text(
                          'Create, view, edit, archive, and manage reserve pools.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const FundComparisonScreen(),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.compare_arrows_rounded, size: 19),
                    label: const Text('Compare'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () => _openFundFormDialog(),
                    style: FilledButton.styleFrom(
                      backgroundColor: isDark ? AppColors.sky : AppColors.navy,
                      foregroundColor:
                          isDark ? AppColors.navyDeep : Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 19),
                    label: const Text('New Fund'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Search & Filter bar
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search funds by name, category, or ID...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final status in const ['Active', 'Archived', 'All'])
                    ChoiceChip(
                      label: Text(status),
                      selected: _statusFilter == status,
                      onSelected: (_) =>
                          setState(() => _statusFilter = status),
                      selectedColor: isDark ? AppColors.sky : AppColors.navy,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _statusFilter == status
                            ? (isDark ? AppColors.navyDeep : Colors.white)
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),

              // Fund cards grid
              if (filtered.isEmpty)
                EmptyState(
                  icon: Icons.account_balance_wallet_outlined,
                  title: _statusFilter == 'Archived'
                      ? 'No archived funds'
                      : 'No matching funds',
                  subtitle: _statusFilter == 'Archived'
                      ? 'Archived reserve pools will appear here.'
                      : 'Create a new fund or adjust your search filter.',
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (!isWide) {
                      return Column(
                        children: [
                          for (final fund in filtered) ...[
                            _buildFundCard(context, fund),
                            const SizedBox(height: 14),
                          ],
                        ],
                      );
                    }
                    const spacing = 16.0;
                    final itemWidth = (constraints.maxWidth - spacing) / 2;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final fund in filtered)
                          SizedBox(
                            width: itemWidth,
                            child: _buildFundCard(context, fund),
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

  Widget _buildFundCard(BuildContext context, _ManagedFund fund) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final useGradient = fund.isFeatured && !fund.isArchived;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;
    final pct = (fund.goalProgress * 100).round();

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => _openFundDetails(fund),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: useGradient ? AppColors.heroCardGradient : null,
            color: useGradient ? null : surface,
            borderRadius: BorderRadius.circular(22),
            border: useGradient ? null : Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: useGradient
                          ? const Color(0x28FFFFFF)
                          : (isDark
                              ? const Color(0xFF103052)
                              : AppColors.skyTint),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_rounded,
                      color: useGradient
                          ? AppColors.skyBright
                          : (isDark ? AppColors.skyBright : AppColors.azure),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: useGradient
                          ? const Color(0x26FFFFFF)
                          : (fund.isArchived
                              ? (isDark
                                  ? AppColors.warningBgDark
                                  : AppColors.warningBgLight)
                              : (isDark
                                  ? AppColors.darkSurfaceAlt
                                  : AppColors.lightSurfaceAlt)),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      fund.isArchived ? 'Archived' : fund.category,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: useGradient
                            ? Colors.white
                            : (fund.isArchived ? AppColors.warning : null),
                      ),
                    ),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    tooltip: 'Manage fund',
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: useGradient
                          ? Colors.white
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary),
                    ),
                    onSelected: (action) {
                      switch (action) {
                        case 'view':
                          _openFundDetails(fund);
                        case 'edit':
                          _openFundFormDialog(existing: fund);
                        case 'archive':
                          _toggleArchive(fund);
                        case 'copy':
                          _copyFundId(fund);
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: Text('View details'),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit fund'),
                      ),
                      PopupMenuItem(
                        value: 'archive',
                        child: Text(
                          fund.isArchived ? 'Restore fund' : 'Archive fund',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'copy',
                        child: Text('Copy Fund ID'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                fund.name,
                style: textTheme.titleLarge?.copyWith(
                  color: useGradient ? Colors.white : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                fund.description,
                style: textTheme.bodySmall?.copyWith(
                  color: useGradient ? const Color(0xFFD6EAFF) : null,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 14),
              Text(
                CurrencyFormatter.formatCents(fund.balanceCents),
                style: textTheme.displaySmall?.copyWith(
                  fontSize: 26,
                  color: useGradient ? Colors.white : null,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: fund.goalProgress,
                  minHeight: 7,
                  backgroundColor: useGradient
                      ? const Color(0x30FFFFFF)
                      : (isDark
                          ? AppColors.darkSurfaceAlt
                          : AppColors.lightSurfaceAlt),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    useGradient
                        ? AppColors.skyBright
                        : (fund.isArchived ? AppColors.warning : AppColors.azure),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$pct% of ${CurrencyFormatter.formatCents(fund.goalCents)}',
                    style: textTheme.labelSmall?.copyWith(
                      color: useGradient ? const Color(0xFFD6EAFF) : null,
                    ),
                  ),
                  Text(
                    '${fund.memberCount} members',
                    style: textTheme.labelSmall?.copyWith(
                      color: useGradient ? AppColors.skyBright : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
