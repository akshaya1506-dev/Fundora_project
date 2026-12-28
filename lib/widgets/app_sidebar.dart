import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/auth_session.dart';

class SidebarNavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int? badgeCount;

  const SidebarNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badgeCount,
  });
}

/// Collapsible navy & light blue left sidebar containing all 10 Fundora
/// destinations plus the pinned Logout action.
class AppSidebar extends StatelessWidget {
  final AuthSession session;
  final int selectedIndex;
  final bool isCollapsed;
  final bool showCollapseToggle;
  final ValueChanged<int> onSelect;
  final VoidCallback onToggleCollapse;
  final VoidCallback onLogout;

  const AppSidebar({
    super.key,
    required this.session,
    required this.selectedIndex,
    required this.isCollapsed,
    required this.onSelect,
    required this.onToggleCollapse,
    required this.onLogout,
    this.showCollapseToggle = true,
  });

  static const List<SidebarNavItem> items = [
    SidebarNavItem(
      icon: Icons.space_dashboard_outlined,
      selectedIcon: Icons.space_dashboard_rounded,
      label: 'Dashboard',
    ),
    SidebarNavItem(
      icon: Icons.search_rounded,
      selectedIcon: Icons.search_rounded,
      label: 'Search',
    ),
    SidebarNavItem(
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet_rounded,
      label: 'Funds',
    ),
    SidebarNavItem(
      icon: Icons.south_west_rounded,
      selectedIcon: Icons.south_west_rounded,
      label: 'Contributions',
    ),
    SidebarNavItem(
      icon: Icons.north_east_rounded,
      selectedIcon: Icons.north_east_rounded,
      label: 'Expenses',
    ),
    SidebarNavItem(
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long_rounded,
      label: 'Transactions',
    ),
    SidebarNavItem(
      icon: Icons.analytics_outlined,
      selectedIcon: Icons.analytics_rounded,
      label: 'Reports',
    ),
    SidebarNavItem(
      icon: Icons.history_outlined,
      selectedIcon: Icons.history_rounded,
      label: 'Activity',
    ),
    SidebarNavItem(
      icon: Icons.notifications_outlined,
      selectedIcon: Icons.notifications_rounded,
      label: 'Notifications',
      badgeCount: 3,
    ),
    SidebarNavItem(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: 'Profile',
    ),
    SidebarNavItem(
      icon: Icons.tune_outlined,
      selectedIcon: Icons.tune_rounded,
      label: 'Settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.navy;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: isCollapsed ? 78 : 252,
      decoration: BoxDecoration(
        color: bg,
        border: Border(right: BorderSide(color: border)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Brand header + collapse toggle
            Padding(
              padding: EdgeInsets.fromLTRB(
                isCollapsed ? 12 : 16,
                16,
                isCollapsed ? 12 : 12,
                12,
              ),
              child: Row(
                mainAxisAlignment: isCollapsed
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.spaceBetween,
                children: [
                  if (!isCollapsed)
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              gradient: AppColors.accentPillGradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.account_balance_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Fundora',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: textPrimary,
                                    letterSpacing: -0.3,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  session.communityName,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    color: textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (showCollapseToggle)
                    IconButton(
                      tooltip: isCollapsed ? 'Expand sidebar' : 'Collapse sidebar',
                      onPressed: onToggleCollapse,
                      style: IconButton.styleFrom(
                        backgroundColor: isDark
                            ? AppColors.darkSurfaceAlt
                            : AppColors.lightSurfaceAlt,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: Icon(
                        isCollapsed
                            ? Icons.keyboard_double_arrow_right_rounded
                            : Icons.keyboard_double_arrow_left_rounded,
                        size: 20,
                        color: isDark ? AppColors.skyBright : AppColors.navy,
                      ),
                    )
                  else if (isCollapsed)
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: AppColors.accentPillGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.account_balance_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
            Divider(height: 1, color: border),
            const SizedBox(height: 8),

            // Scrollable nav items
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isSelected = index == selectedIndex;
                  return _SidebarTile(
                    icon: isSelected ? item.selectedIcon : item.icon,
                    label: item.label,
                    badgeCount: item.badgeCount,
                    isSelected: isSelected,
                    isCollapsed: isCollapsed,
                    onTap: () => onSelect(index),
                  );
                },
              ),
            ),

            Divider(height: 1, color: border),

            // Pinned Logout button
            Padding(
              padding: const EdgeInsets.all(10),
              child: _SidebarTile(
                icon: Icons.logout_rounded,
                label: 'Logout',
                isSelected: false,
                isCollapsed: isCollapsed,
                isDestructive: true,
                onTap: onLogout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int? badgeCount;
  final bool isSelected;
  final bool isCollapsed;
  final bool isDestructive;
  final VoidCallback onTap;

  const _SidebarTile({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.isCollapsed,
    required this.onTap,
    this.badgeCount,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color fgColor;
    final Color bgColor;

    if (isDestructive) {
      fgColor = AppColors.outflow;
      bgColor = Colors.transparent;
    } else if (isSelected) {
      fgColor = isDark ? AppColors.skyBright : AppColors.navy;
      bgColor = isDark ? AppColors.navyMid : AppColors.skyTint;
    } else {
      fgColor =
          isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
      bgColor = Colors.transparent;
    }

    final iconColor = isDestructive
        ? AppColors.outflow
        : (isSelected
            ? (isDark ? AppColors.sky : AppColors.azure)
            : fgColor);

    final content = Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 46,
          padding: EdgeInsets.symmetric(horizontal: isCollapsed ? 0 : 12),
          child: Row(
            mainAxisAlignment: isCollapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Icon(icon, size: 21, color: iconColor),
              if (!isCollapsed) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: fgColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (badgeCount != null && badgeCount! > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.sky : AppColors.azure,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.navyDeep : Colors.white,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );

    if (isCollapsed) {
      return Tooltip(
        message: label,
        waitDuration: const Duration(milliseconds: 250),
        child: content,
      );
    }
    return content;
  }
}
