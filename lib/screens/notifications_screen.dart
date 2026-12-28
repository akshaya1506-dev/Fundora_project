import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_layout.dart';

enum _NotificationCategory {
  contribution,
  expense,
  fundUpdate,
  announcement,
}

class _AppNotification {
  final String id;
  final String title;
  final String message;
  final String timestamp;
  final _NotificationCategory category;
  bool isRead;

  _AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.category,
    this.isRead = false,
  });
}

/// Interactive in-app Notifications center covering contributions, expenses,
/// fund updates, and community announcements.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'All';

  static const List<String> _filters = [
    'All',
    'Contributions',
    'Expenses',
    'Fund Updates',
    'Announcements',
  ];

  final List<_AppNotification> _notifications = [
    _AppNotification(
      id: 'nt-1',
      title: 'New Contribution Recorded',
      message:
          'Elena Vance recorded Annual Civic Dues — Batch #12 (+\$8,400.00). Receipt RCPT-2026-1048 verified.',
      timestamp: '12m ago',
      category: _NotificationCategory.contribution,
    ),
    _AppNotification(
      id: 'nt-2',
      title: 'Expense Receipt Pending Review',
      message:
          'Winter Food Drive Supplies (\$3,150.00) by David Okafor is awaiting treasurer verification.',
      timestamp: '1h ago',
      category: _NotificationCategory.expense,
    ),
    _AppNotification(
      id: 'nt-3',
      title: 'Ledger Integrity Verified',
      message:
          'Oakridge Community Fund passed hash-chain verification across all chained entries (head 4f8e2b19).',
      timestamp: '3h ago',
      category: _NotificationCategory.fundUpdate,
    ),
    _AppNotification(
      id: 'nt-4',
      title: 'Town Hall Meeting Announced',
      message:
          'Quarterly transparency review is scheduled for January 10 at 6:00 PM in the Civic Center.',
      timestamp: '1d ago',
      category: _NotificationCategory.announcement,
      isRead: true,
    ),
    _AppNotification(
      id: 'nt-5',
      title: 'Matching Grant Received',
      message:
          'Harbor Credit Union contributed +\$12,000.00 under reference GRNT-2026-09.',
      timestamp: '2d ago',
      category: _NotificationCategory.contribution,
      isRead: true,
    ),
    _AppNotification(
      id: 'nt-6',
      title: 'Goal Milestone Reached',
      message:
          'Oakridge Community Fund crossed 80% of its \$60,000.00 annual reserve target.',
      timestamp: '4d ago',
      category: _NotificationCategory.fundUpdate,
      isRead: true,
    ),
  ];

  (IconData, Color, String) _categoryMeta(_NotificationCategory cat) {
    return switch (cat) {
      _NotificationCategory.contribution => (
          Icons.south_west_rounded,
          AppColors.inflow,
          'Contribution',
        ),
      _NotificationCategory.expense => (
          Icons.north_east_rounded,
          AppColors.outflow,
          'Expense',
        ),
      _NotificationCategory.fundUpdate => (
          Icons.account_balance_wallet_rounded,
          AppColors.azure,
          'Fund Update',
        ),
      _NotificationCategory.announcement => (
          Icons.campaign_rounded,
          AppColors.warning,
          'Announcement',
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;

    final unreadCount = _notifications.where((n) => !n.isRead).length;

    final filtered = _notifications.where((n) {
      return switch (_selectedFilter) {
        'All' => true,
        'Contributions' => n.category == _NotificationCategory.contribution,
        'Expenses' => n.category == _NotificationCategory.expense,
        'Fund Updates' => n.category == _NotificationCategory.fundUpdate,
        'Announcements' => n.category == _NotificationCategory.announcement,
        _ => true,
      };
    }).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 16, bottom: 28),
        child: ResponsiveContainer(
          maxWidth: 860,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header + Mark all read
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Notifications',
                              style: textTheme.headlineMedium,
                            ),
                            if (unreadCount > 0) ...[
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.sky
                                      : AppColors.azure,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  '$unreadCount new',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppColors.navyDeep
                                        : Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Alerts for contributions, expenses, fund updates, and community announcements.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (unreadCount > 0)
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          for (final n in _notifications) {
                            n.isRead = true;
                          }
                        });
                      },
                      icon: const Icon(Icons.done_all_rounded, size: 18),
                      label: const Text('Mark all read'),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // Category filter chips
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final selected = _selectedFilter == filter;
                    return ChoiceChip(
                      label: Text(filter),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedFilter = filter),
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

              if (filtered.isEmpty)
                const EmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'All caught up',
                  subtitle: 'No notifications in this category right now.',
                )
              else
                for (final item in filtered) ...[
                  _buildNotificationCard(
                    context,
                    item,
                    surface: surface,
                    border: border,
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    _AppNotification item, {
    required Color surface,
    required Color border,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final meta = _categoryMeta(item.category);

    return Material(
      color: item.isRead
          ? surface
          : (isDark ? const Color(0xFF102442) : const Color(0xFFEFF7FF)),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          setState(() => item.isRead = true);
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: item.isRead
                  ? border
                  : (isDark ? AppColors.navySoft : AppColors.skyBorder),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: meta.$2.withAlpha(28),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(meta.$1, size: 20, color: meta.$2),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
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
                        const Spacer(),
                        Text(item.timestamp, style: textTheme.labelSmall),
                        if (!item.isRead) ...[
                          const SizedBox(width: 7),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.sky : AppColors.azure,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight:
                            item.isRead ? FontWeight.w600 : FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(item.message, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
