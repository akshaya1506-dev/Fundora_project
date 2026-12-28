import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/hash_helper.dart';
import '../models/fund_transaction.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_card.dart';
import '../widgets/verification_badge.dart';

class _ExpenseRecord {
  final String id;
  final String title;
  final String submittedBy;
  final String vendorName;
  final int amountCents;
  final DateTime date;
  final String category;
  final String description;
  final String receiptFileName;
  final String receiptRef;
  final String entryHash;
  final VerificationStatus status;

  const _ExpenseRecord({
    required this.id,
    required this.title,
    required this.submittedBy,
    required this.vendorName,
    required this.amountCents,
    required this.date,
    required this.category,
    required this.description,
    required this.receiptFileName,
    required this.receiptRef,
    required this.entryHash,
    required this.status,
  });
}

/// Expense Tracking page with submitter/vendor details, amount, date,
/// description, receipt upload attachment preview, and full history.
class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _selectedCategory = 'All';
  String _query = '';
  int _nextId = 8840;

  static const List<String> _categories = [
    'All',
    'Infrastructure',
    'Relief',
    'Education',
    'Operations',
    'Events',
  ];

  final List<_ExpenseRecord> _expenses = [
    _ExpenseRecord(
      id: 'EX-8839',
      title: 'Solar Pathway Lighting Install',
      submittedBy: 'Marcus Chen',
      vendorName: 'BrightPath Solar Co.',
      amountCents: 560000,
      date: DateTime(2026, 12, 19),
      category: 'Infrastructure',
      description:
          'Vendor payment for 16 LED solar bollards along West Park walkway.',
      receiptFileName: 'invoice_brightpath_8834.pdf',
      receiptRef: 'INV-8834-SL',
      entryHash: '9a1d7c4f3b21',
      status: VerificationStatus.verified,
    ),
    _ExpenseRecord(
      id: 'EX-8838',
      title: 'Winter Food Drive Supplies',
      submittedBy: 'David Okafor',
      vendorName: 'Valley Wholesale Foods',
      amountCents: 315000,
      date: DateTime(2026, 12, 11),
      category: 'Relief',
      description:
          'Bulk pantry kits delivered to 65 registered community households.',
      receiptFileName: 'receipt_valley_food_8812.jpg',
      receiptRef: 'INV-8812-FD',
      entryHash: '7e0a4d32c810',
      status: VerificationStatus.pending,
    ),
    _ExpenseRecord(
      id: 'EX-8837',
      title: 'Youth Coding Lab Laptops',
      submittedBy: 'Sofia Patel',
      vendorName: 'RefurbTech Solutions',
      amountCents: 440000,
      date: DateTime(2026, 12, 6),
      category: 'Education',
      description:
          'Four refurbished laptops for the community center library lab.',
      receiptFileName: 'invoice_refurbtech_8790.pdf',
      receiptRef: 'INV-8790-ED',
      entryHash: '5d4f1a8c0e44',
      status: VerificationStatus.verified,
    ),
  ];

  Future<void> _openAddExpenseDialog() async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final submitterCtrl = TextEditingController();
    final vendorCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final refCtrl = TextEditingController(text: 'INV-$_nextId');
    var category = 'Infrastructure';
    String? attachedReceipt;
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
              title: const Text('Record Expense'),
              content: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: titleCtrl,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Expense Title',
                            prefixIcon: Icon(Icons.receipt_long_outlined),
                          ),
                          validator: (v) =>
                              (v?.trim().isEmpty ?? true) ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: submitterCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Submitted By',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (v) =>
                              (v?.trim().isEmpty ?? true) ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: vendorCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Vendor / Payee',
                            prefixIcon: Icon(Icons.storefront_outlined),
                          ),
                          validator: (v) =>
                              (v?.trim().isEmpty ?? true) ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: amountCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Amount (\$)',
                            prefixIcon: Icon(Icons.attach_money_rounded),
                          ),
                          validator: (v) {
                            final parsed = double.tryParse(v?.trim() ?? '');
                            if (parsed == null || parsed <= 0) {
                              return 'Enter an amount greater than 0';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: category,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            prefixIcon: Icon(Icons.category_outlined),
                          ),
                          items: [
                            for (final c in _categories.where((e) => e != 'All'))
                              DropdownMenuItem(value: c, child: Text(c)),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setDialogState(() => category = v);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: refCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Invoice / Receipt Ref',
                            prefixIcon: Icon(Icons.tag_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: descCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            prefixIcon: Icon(Icons.notes_rounded),
                          ),
                          validator: (v) =>
                              (v?.trim().isEmpty ?? true) ? 'Required' : null,
                        ),
                        const SizedBox(height: 14),

                        // Receipt upload control (offline-safe filename attachment)
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            final fileName =
                                'receipt_${refCtrl.text.trim().toLowerCase().replaceAll(' ', '_')}.pdf';
                            setDialogState(() => attachedReceipt = fileName);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceAlt
                                  : AppColors.lightSurfaceAlt,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: attachedReceipt != null
                                    ? AppColors.inflow
                                    : (isDark
                                        ? AppColors.darkBorder
                                        : AppColors.skyBorder),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  attachedReceipt != null
                                      ? Icons.check_circle_rounded
                                      : Icons.upload_file_rounded,
                                  color: attachedReceipt != null
                                      ? AppColors.inflow
                                      : (isDark
                                          ? AppColors.skyBright
                                          : AppColors.azure),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        attachedReceipt != null
                                            ? 'Receipt Attached'
                                            : 'Upload Receipt (PDF / JPG)',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                      Text(
                                        attachedReceipt ??
                                            'Tap to attach invoice receipt (demo preview)',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                if (attachedReceipt != null)
                                  IconButton(
                                    tooltip: 'Remove attachment',
                                    icon: const Icon(Icons.close_rounded,
                                        size: 18),
                                    onPressed: () {
                                      setDialogState(
                                        () => attachedReceipt = null,
                                      );
                                    },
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
                    final amountCents =
                        (double.parse(amountCtrl.text.trim()) * 100).round();
                    final prevHash = _expenses.isNotEmpty
                        ? _expenses.first.entryHash
                        : '000000000000';
                    final payload =
                        '${titleCtrl.text.trim()}|$amountCents|${vendorCtrl.text.trim()}';

                    final record = _ExpenseRecord(
                      id: 'EX-${_nextId++}',
                      title: titleCtrl.text.trim(),
                      submittedBy: submitterCtrl.text.trim(),
                      vendorName: vendorCtrl.text.trim(),
                      amountCents: amountCents,
                      date: DateTime.now(),
                      category: category,
                      description: descCtrl.text.trim(),
                      receiptFileName: attachedReceipt ?? 'No receipt attached',
                      receiptRef: refCtrl.text.trim().isEmpty
                          ? 'INV-$_nextId'
                          : refCtrl.text.trim(),
                      entryHash: HashHelper.ledgerEntryHash(
                        prevHash: prevHash,
                        payload: payload,
                      ),
                      status: attachedReceipt != null
                          ? VerificationStatus.verified
                          : VerificationStatus.pending,
                    );

                    setState(() => _expenses.insert(0, record));
                    Navigator.of(dialogContext).pop();
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text('Expense ${record.receiptRef} recorded.'),
                      ),
                    );
                  },
                  child: const Text('Save Expense'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(() {
      titleCtrl.dispose();
      submitterCtrl.dispose();
      vendorCtrl.dispose();
      amountCtrl.dispose();
      descCtrl.dispose();
      refCtrl.dispose();
    });
  }

  void _openDetails(_ExpenseRecord expense) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
              Expanded(child: Text(expense.title)),
              VerificationBadge(status: expense.status, compact: true),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  CurrencyFormatter.formatCents(-expense.amountCents),
                  style: textTheme.displaySmall?.copyWith(
                    fontSize: 28,
                    color: AppColors.outflow,
                  ),
                ),
                const SizedBox(height: 12),
                _ExpenseDetailLine(label: 'Expense ID', value: expense.id),
                _ExpenseDetailLine(
                  label: 'Submitted By',
                  value: expense.submittedBy,
                ),
                _ExpenseDetailLine(label: 'Vendor', value: expense.vendorName),
                _ExpenseDetailLine(
                  label: 'Invoice Ref',
                  value: expense.receiptRef,
                ),
                _ExpenseDetailLine(label: 'Category', value: expense.category),
                _ExpenseDetailLine(
                  label: 'Date',
                  value: DateFormatter.shortDate(expense.date),
                ),
                _ExpenseDetailLine(
                  label: 'Receipt File',
                  value: expense.receiptFileName,
                ),
                _ExpenseDetailLine(label: 'Ledger Hash', value: expense.entryHash),
                const SizedBox(height: 10),
                Text('Description', style: textTheme.labelSmall),
                const SizedBox(height: 3),
                Text(expense.description, style: textTheme.bodySmall),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: expense.receiptRef));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text('Copied reference: ${expense.receiptRef}'),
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
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isWide = !ResponsiveLayout.isMobile(context);
    final textTheme = Theme.of(context).textTheme;

    final filtered = _expenses.where((e) {
      final matchesCat =
          _selectedCategory == 'All' || e.category == _selectedCategory;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.vendorName.toLowerCase().contains(q) ||
          e.submittedBy.toLowerCase().contains(q) ||
          e.receiptRef.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();

    final totalSpent = _expenses.fold<int>(0, (sum, e) => sum + e.amountCents);
    final verifiedCount = _expenses
        .where((e) => e.status == VerificationStatus.verified)
        .length;
    final pendingCount = _expenses
        .where((e) => e.status == VerificationStatus.pending)
        .length;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 16, bottom: 28),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Expense Tracking',
                            style: textTheme.headlineMedium),
                        const SizedBox(height: 3),
                        Text(
                          'Monitor disbursements, descriptions, and uploaded receipts.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: _openAddExpenseDialog,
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
                    label: const Text('Add Expense'),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Summary KPI Row
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = isDesktop ? 4 : 2;
                  const spacing = 12.0;
                  final itemWidth =
                      (constraints.maxWidth - spacing * (cols - 1)) / cols;
                  final cards = [
                    StatCard(
                      label: 'Total Expenses',
                      value: CurrencyFormatter.formatCents(totalSpent),
                      icon: Icons.north_east_rounded,
                      accentColor: AppColors.outflow,
                      iconBgColor: isDark
                          ? AppColors.outflowBgDark
                          : AppColors.outflowBgLight,
                    ),
                    StatCard(
                      label: 'Total Records',
                      value: '${_expenses.length}',
                      icon: Icons.receipt_long_rounded,
                      accentColor: isDark ? AppColors.sky : AppColors.azure,
                      iconBgColor: isDark
                          ? const Color(0xFF103052)
                          : AppColors.skyTint,
                    ),
                    StatCard(
                      label: 'Verified Receipts',
                      value: '$verifiedCount',
                      icon: Icons.verified_user_rounded,
                      accentColor: AppColors.inflow,
                      iconBgColor: isDark
                          ? AppColors.inflowBgDark
                          : AppColors.inflowBgLight,
                    ),
                    StatCard(
                      label: 'Pending Review',
                      value: '$pendingCount',
                      icon: Icons.schedule_rounded,
                      accentColor: AppColors.warning,
                      iconBgColor: isDark
                          ? AppColors.warningBgDark
                          : AppColors.warningBgLight,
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
              const SizedBox(height: 18),

              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search title, vendor, submitter, or invoice ref...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final selected = _selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                      selectedColor: isDark ? AppColors.sky : AppColors.navy,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? (isDark ? AppColors.navyDeep : Colors.white)
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              Text('Expense History', style: textTheme.titleLarge),
              const SizedBox(height: 10),

              if (filtered.isEmpty)
                const EmptyState(
                  icon: Icons.receipt_outlined,
                  title: 'No matching expenses',
                  subtitle: 'Adjust your search or record a new expense.',
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (!isWide) {
                      return Column(
                        children: [
                          for (final item in filtered) ...[
                            _buildCard(context, item),
                            const SizedBox(height: 12),
                          ],
                        ],
                      );
                    }
                    const spacing = 14.0;
                    final itemWidth = (constraints.maxWidth - spacing) / 2;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final item in filtered)
                          SizedBox(
                            width: itemWidth,
                            child: _buildCard(context, item),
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

  Widget _buildCard(BuildContext context, _ExpenseRecord expense) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openDetails(expense),
        child: Container(
          padding: const EdgeInsets.all(16),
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
                      color: isDark
                          ? AppColors.outflowBgDark
                          : AppColors.outflowBgLight,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.north_east_rounded,
                      size: 19,
                      color: AppColors.outflow,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          expense.title,
                          style: textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${expense.vendorName}  •  By ${expense.submittedBy}',
                          style: textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    CurrencyFormatter.formatCents(-expense.amountCents),
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.outflow,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                expense.description,
                style: textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: border),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.attach_file_rounded,
                        size: 14,
                        color: isDark ? AppColors.skyBright : AppColors.azure,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        expense.receiptFileName,
                        style: textTheme.labelSmall?.copyWith(
                          color: isDark ? AppColors.skyBright : AppColors.azure,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '• ${DateFormatter.shortDate(expense.date)}',
                    style: textTheme.labelSmall,
                  ),
                  VerificationBadge(status: expense.status, compact: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpenseDetailLine extends StatelessWidget {
  final String label;
  final String value;

  const _ExpenseDetailLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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
