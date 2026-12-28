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

class _ContributionRecord {
  final String id;
  final String contributorName;
  final String contributorEmail;
  final int amountCents;
  final DateTime date;
  final String paymentReference;
  final String paymentMethod;
  final String category;
  final String note;
  final String entryHash;
  final VerificationStatus status;

  const _ContributionRecord({
    required this.id,
    required this.contributorName,
    required this.contributorEmail,
    required this.amountCents,
    required this.date,
    required this.paymentReference,
    required this.paymentMethod,
    required this.category,
    required this.note,
    required this.entryHash,
    required this.status,
  });
}

/// Contributions Management page with contributor details, amount, date,
/// payment reference, verification status, recording form, and full history.
class ContributionsScreen extends StatefulWidget {
  const ContributionsScreen({super.key});

  @override
  State<ContributionsScreen> createState() => _ContributionsScreenState();
}

class _ContributionsScreenState extends State<ContributionsScreen> {
  String _selectedCategory = 'All';
  String _query = '';
  int _nextId = 1052;

  static const List<String> _categories = [
    'All',
    'Dues',
    'Grants',
    'Donations',
    'Sponsorship',
  ];

  static const List<String> _methods = [
    'Bank Transfer',
    'Card',
    'UPI',
    'Check',
    'Cash',
  ];

  final List<_ContributionRecord> _contributions = [
    _ContributionRecord(
      id: 'CN-1051',
      contributorName: 'Elena Vance',
      contributorEmail: 'elena.vance@oakridge.org',
      amountCents: 840000,
      date: DateTime(2026, 12, 22),
      paymentReference: 'RCPT-2026-1048',
      paymentMethod: 'Bank Transfer',
      category: 'Dues',
      note: 'Monthly dues collected from 42 verified household members.',
      entryHash: '4f8e2b19a31c',
      status: VerificationStatus.verified,
    ),
    _ContributionRecord(
      id: 'CN-1050',
      contributorName: 'Harbor Credit Union',
      contributorEmail: 'grants@harborcu.example',
      amountCents: 1200000,
      date: DateTime(2026, 12, 15),
      paymentReference: 'GRNT-2026-09',
      paymentMethod: 'Bank Transfer',
      category: 'Grants',
      note: 'Year-end community matching grant for winter relief programs.',
      entryHash: '2c5b8e11d904',
      status: VerificationStatus.verified,
    ),
    _ContributionRecord(
      id: 'CN-1049',
      contributorName: 'Priya Nair',
      contributorEmail: 'priya.nair@community.org',
      amountCents: 250000,
      date: DateTime(2026, 12, 10),
      paymentReference: 'UPI-88340219',
      paymentMethod: 'UPI',
      category: 'Donations',
      note: 'Supporting the Youth Coding Lab laptops purchase.',
      entryHash: '91bc04e7a2f1',
      status: VerificationStatus.verified,
    ),
    _ContributionRecord(
      id: 'CN-1048',
      contributorName: 'Northside Hardware',
      contributorEmail: 'accounts@northsidehw.example',
      amountCents: 450000,
      date: DateTime(2026, 12, 4),
      paymentReference: 'CHK-004192',
      paymentMethod: 'Check',
      category: 'Sponsorship',
      note: 'Sponsored materials for solar pathway lighting project.',
      entryHash: '7a03d5c8b6e2',
      status: VerificationStatus.pending,
    ),
  ];

  Future<void> _openAddContributionDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final refCtrl = TextEditingController(
      text: 'RCPT-2026-$_nextId',
    );
    final noteCtrl = TextEditingController();
    var method = _methods.first;
    var category = 'Dues';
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
              title: const Text('Record Contribution'),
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
                          controller: nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Contributor Name',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (v) =>
                              (v?.trim().isEmpty ?? true) ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Contributor Email',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                          validator: (v) {
                            final t = v?.trim() ?? '';
                            if (t.isEmpty) return 'Required';
                            if (!t.contains('@')) return 'Enter valid email';
                            return null;
                          },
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
                        TextFormField(
                          controller: refCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Payment Reference / Receipt ID',
                            prefixIcon: Icon(Icons.receipt_outlined),
                          ),
                          validator: (v) =>
                              (v?.trim().isEmpty ?? true) ? 'Required' : null,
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
                        DropdownButtonFormField<String>(
                          value: method,
                          decoration: const InputDecoration(
                            labelText: 'Payment Method',
                            prefixIcon: Icon(Icons.payments_outlined),
                          ),
                          items: [
                            for (final m in _methods)
                              DropdownMenuItem(value: m, child: Text(m)),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setDialogState(() => method = v);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: noteCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Notes (Optional)',
                            prefixIcon: Icon(Icons.notes_rounded),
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
                    final prevHash = _contributions.isNotEmpty
                        ? _contributions.first.entryHash
                        : '000000000000';
                    final payload =
                        '${nameCtrl.text.trim()}|$amountCents|${refCtrl.text.trim()}';
                    final record = _ContributionRecord(
                      id: 'CN-${_nextId++}',
                      contributorName: nameCtrl.text.trim(),
                      contributorEmail: emailCtrl.text.trim().toLowerCase(),
                      amountCents: amountCents,
                      date: DateTime.now(),
                      paymentReference: refCtrl.text.trim(),
                      paymentMethod: method,
                      category: category,
                      note: noteCtrl.text.trim().isEmpty
                          ? 'Recorded contribution via $method.'
                          : noteCtrl.text.trim(),
                      entryHash: HashHelper.ledgerEntryHash(
                        prevHash: prevHash,
                        payload: payload,
                      ),
                      status: VerificationStatus.verified,
                    );

                    setState(() => _contributions.insert(0, record));
                    Navigator.of(dialogContext).pop();
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(
                          'Contribution ${record.paymentReference} recorded.',
                        ),
                      ),
                    );
                  },
                  child: const Text('Save Contribution'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(() {
      nameCtrl.dispose();
      emailCtrl.dispose();
      amountCtrl.dispose();
      refCtrl.dispose();
      noteCtrl.dispose();
    });
  }

  void _openDetails(_ContributionRecord record) {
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
              Expanded(child: Text(record.contributorName)),
              VerificationBadge(status: record.status, compact: true),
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
                    record.amountCents,
                    showSign: true,
                  ),
                  style: textTheme.displaySmall?.copyWith(
                    fontSize: 28,
                    color: AppColors.inflow,
                  ),
                ),
                const SizedBox(height: 12),
                _DetailLine(label: 'Contribution ID', value: record.id),
                _DetailLine(
                  label: 'Contributor Email',
                  value: record.contributorEmail,
                ),
                _DetailLine(
                  label: 'Payment Reference',
                  value: record.paymentReference,
                ),
                _DetailLine(
                  label: 'Payment Method',
                  value: record.paymentMethod,
                ),
                _DetailLine(label: 'Category', value: record.category),
                _DetailLine(
                  label: 'Date',
                  value: DateFormatter.shortDate(record.date),
                ),
                _DetailLine(label: 'Ledger Hash', value: record.entryHash),
                const SizedBox(height: 10),
                Text('Note', style: textTheme.labelSmall),
                const SizedBox(height: 3),
                Text(record.note, style: textTheme.bodySmall),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(
                  ClipboardData(text: record.paymentReference),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text(
                      'Copied reference: ${record.paymentReference}',
                    ),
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

    final filtered = _contributions.where((c) {
      final matchesCat =
          _selectedCategory == 'All' || c.category == _selectedCategory;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          c.contributorName.toLowerCase().contains(q) ||
          c.contributorEmail.toLowerCase().contains(q) ||
          c.paymentReference.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();

    final totalCollected =
        _contributions.fold<int>(0, (sum, c) => sum + c.amountCents);
    final uniqueContributors =
        _contributions.map((c) => c.contributorEmail).toSet().length;
    final averageCents = _contributions.isEmpty
        ? 0
        : totalCollected ~/ _contributions.length;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 16, bottom: 28),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header + Add Contribution button
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Contributions', style: textTheme.headlineMedium),
                        const SizedBox(height: 3),
                        Text(
                          'Track contributor details, payment references, and receipt history.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: _openAddContributionDialog,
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
                    label: const Text('Add Contribution'),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Summary KPI cards
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = isDesktop ? 4 : 2;
                  const spacing = 12.0;
                  final itemWidth =
                      (constraints.maxWidth - spacing * (cols - 1)) / cols;
                  final cards = [
                    StatCard(
                      label: 'Total Collected',
                      value: CurrencyFormatter.formatCents(totalCollected),
                      icon: Icons.south_west_rounded,
                      accentColor: AppColors.inflow,
                      iconBgColor: isDark
                          ? AppColors.inflowBgDark
                          : AppColors.inflowBgLight,
                    ),
                    StatCard(
                      label: 'Contributions',
                      value: '${_contributions.length}',
                      icon: Icons.receipt_long_rounded,
                      accentColor: isDark ? AppColors.sky : AppColors.azure,
                      iconBgColor: isDark
                          ? const Color(0xFF103052)
                          : AppColors.skyTint,
                    ),
                    StatCard(
                      label: 'Contributors',
                      value: '$uniqueContributors',
                      icon: Icons.groups_rounded,
                      accentColor:
                          isDark ? AppColors.skyBright : AppColors.navy,
                      iconBgColor: isDark
                          ? AppColors.darkSurfaceAlt
                          : AppColors.lightSurfaceAlt,
                    ),
                    StatCard(
                      label: 'Average Gift',
                      value: CurrencyFormatter.formatCents(averageCents),
                      icon: Icons.insights_rounded,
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

              // Search & category filter
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search contributor, email, or payment ref...',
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

              Text('Contribution History', style: textTheme.titleLarge),
              const SizedBox(height: 10),

              if (filtered.isEmpty)
                const EmptyState(
                  icon: Icons.volunteer_activism_outlined,
                  title: 'No matching contributions',
                  subtitle: 'Adjust your search or record a new contribution.',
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

  Widget _buildCard(BuildContext context, _ContributionRecord record) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openDetails(record),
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
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: isDark
                        ? AppColors.inflowBgDark
                        : AppColors.inflowBgLight,
                    child: Text(
                      record.contributorName[0].toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.inflow,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.contributorName,
                          style: textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          record.contributorEmail,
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
                      record.amountCents,
                      showSign: true,
                    ),
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.inflow,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: border),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Ref: ${record.paymentReference}',
                    style: textTheme.labelSmall?.copyWith(
                      color: isDark ? AppColors.skyBright : AppColors.azure,
                    ),
                  ),
                  Text(
                    '• ${record.paymentMethod}',
                    style: textTheme.labelSmall,
                  ),
                  Text(
                    '• ${DateFormatter.shortDate(record.date)}',
                    style: textTheme.labelSmall,
                  ),
                  VerificationBadge(status: record.status, compact: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;

  const _DetailLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 126,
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
