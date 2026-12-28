import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_layout.dart';

enum _ActivityType { userAction, fundChange, transaction }

class _ActivityEvent {
  final String id;
  final String title;
  final String description;
  final String actor;
  final String timestamp;
  final String hash;
  final _ActivityType type;

  const _ActivityEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.actor,
    required this.timestamp,
    required this.hash,
    required this.type,
  });
}

/// Transparent chronological Activity History timeline recording user actions,
/// fund changes, and ledger transactions with hash references.
class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  String _filter = 'All';
  String _query = '';

  static const List<String> _filters = [
    'All',
    'User Actions',
    'Fund Changes',
    'Transactions',
  ];

  static const List<_ActivityEvent> _events = [
    _ActivityEvent(
      id: 'ACT-908',
      title: 'Contribution Verified',
      description:
          'Annual Civic Dues — Batch #12 (+\$8,400.00) added with receipt RCPT-2026-1048.',
      actor: 'Elena Vance',
      timestamp: 'Today, 12:34 PM',
      hash: '4f8e2b19a31c',
      type: _ActivityType.transaction,
    ),
    _ActivityEvent(
      id: 'ACT-907',
      title: 'Integrity Audit Completed',
      description:
          'Automated hash-chain verification passed across all ledger entries.',
      actor: 'System Audit',
      timestamp: 'Today, 12:40 PM',
      hash: '4f8e2b19a31c',
      type: _ActivityType.userAction,
    ),
    _ActivityEvent(
      id: 'ACT-906',
      title: 'Fund Goal Updated',
      description:
          'Emergency Relief Reserve target adjusted from \$18,000.00 to \$20,000.00.',
      actor: 'Marcus Chen',
      timestamp: 'Yesterday, 4:15 PM',
      hash: '9c1a04d2f870',
      type: _ActivityType.fundChange,
    ),
    _ActivityEvent(
      id: 'ACT-905',
      title: 'Expense Receipt Uploaded',
      description:
          'Attached invoice_brightpath_8834.pdf for Solar Pathway Lighting Install.',
      actor: 'Marcus Chen',
      timestamp: 'Dec 19, 2026 • 11:20 AM',
      hash: '9a1d7c4f3b21',
      type: _ActivityType.transaction,
    ),
    _ActivityEvent(
      id: 'ACT-904',
      title: 'Member Signed In',
      description: 'Authenticated session started with Remember Me enabled.',
      actor: 'Priya Nair',
      timestamp: 'Dec 15, 2026 • 9:05 AM',
      hash: '2c5b8e11d904',
      type: _ActivityType.userAction,
    ),
    _ActivityEvent(
      id: 'ACT-903',
      title: 'New Community Fund Created',
      description:
          'Neighborhood Youth Fund created with target goal of \$12,000.00.',
      actor: 'Sofia Patel',
      timestamp: 'Dec 6, 2026 • 2:48 PM',
      hash: '5d4f1a8c0e44',
      type: _ActivityType.fundChange,
    ),
  ];

  (IconData, Color, String) _meta(_ActivityType type) => switch (type) {
        _ActivityType.userAction => (
            Icons.person_outline_rounded,
            AppColors.azure,
            'User Action',
          ),
        _ActivityType.fundChange => (
            Icons.account_balance_wallet_outlined,
            AppColors.warning,
            'Fund Change',
          ),
        _ActivityType.transaction => (
            Icons.receipt_long_outlined,
            AppColors.inflow,
            'Transaction',
          ),
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;

    final filtered = _events.where((e) {
      final matchesFilter = switch (_filter) {
        'All' => true,
        'User Actions' => e.type == _ActivityType.userAction,
        'Fund Changes' => e.type == _ActivityType.fundChange,
        'Transactions' => e.type == _ActivityType.transaction,
        _ => true,
      };
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.description.toLowerCase().contains(q) ||
          e.actor.toLowerCase().contains(q) ||
          e.hash.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 16, bottom: 28),
        child: ResponsiveContainer(
          maxWidth: 900,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Activity History', style: textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Chronological transparency log of user actions, fund changes, and transactions.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 16),

              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search activity, member, or audit hash...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final f in _filters)
                    ChoiceChip(
                      label: Text(f),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                      selectedColor: isDark ? AppColors.sky : AppColors.navy,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _filter == f
                            ? (isDark ? AppColors.navyDeep : Colors.white)
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              if (filtered.isEmpty)
                const EmptyState(
                  icon: Icons.history_rounded,
                  title: 'No matching activity',
                  subtitle: 'Adjust your search or category filter.',
                )
              else
                for (var i = 0; i < filtered.length; i++)
                  _TimelineRow(
                    event: filtered[i],
                    meta: _meta(filtered[i].type),
                    isLast: i == filtered.length - 1,
                    surface: surface,
                    border: border,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final _ActivityEvent event;
  final (IconData, Color, String) meta;
  final bool isLast;
  final Color surface;
  final Color border;

  const _TimelineRow({
    required this.event,
    required this.meta,
    required this.isLast,
    required this.surface,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline icon + connector line
          SizedBox(
            width: 44,
            child: Column(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: meta.$2.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(meta.$1, size: 18, color: meta.$2),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Event card
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: meta.$2.withAlpha(24),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            meta.$3,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: meta.$2,
                            ),
                          ),
                        ),
                        Text(event.timestamp, style: textTheme.labelSmall),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(event.title, style: textTheme.titleMedium),
                    const SizedBox(height: 3),
                    Text(event.description, style: textTheme.bodySmall),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text(
                          'By ${event.actor}',
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${event.id}  •  #${event.hash}',
                          style: textTheme.labelSmall?.copyWith(
                            color: isDark
                                ? AppColors.skyBright
                                : AppColors.azure,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
