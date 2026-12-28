import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/auth_session.dart';
import '../screens/activity_history_screen.dart';
import '../screens/contributions_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/expenses_screen.dart';
import '../screens/funds_screen.dart';
import '../screens/global_search_screen.dart';
import '../screens/ledger_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/settings_screen.dart';
import 'app_sidebar.dart';
import 'responsive_layout.dart';

/// Adaptive navigation shell with a collapsible left sidebar containing:
/// Dashboard, Funds, Contributions, Expenses, Transactions, Reports,
/// Notifications, Profile, Settings, and Logout.
class AppShell extends StatefulWidget {
  final AuthSession session;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onLogout;

  const AppShell({
    super.key,
    required this.session,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onLogout,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _selectedIndex = 0;
  bool? _userCollapsedOverride;

  void _navigateTo(int index) {
    setState(() => _selectedIndex = index);
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmLogout() async {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirmed = await showDialog<bool>(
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.outflowBgDark
                      : AppColors.outflowBgLight,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.outflow,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(child: Text('Log Out')),
            ],
          ),
          content: Text(
            'Are you sure you want to log out of ${widget.session.email}? '
            'Your active session will be invalidated and you will be redirected to the login page.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.outflow,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      widget.onLogout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useDrawer = width < 768;
    final isCollapsed =
        _userCollapsedOverride ?? (width < ResponsiveLayout.desktopBreakpoint);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentLabel = AppSidebar.items[_selectedIndex].label;

    final screens = [
      DashboardScreen(
        userName: widget.session.fullName,
        communityName: widget.session.communityName,
        onViewFunds: () => _navigateTo(2),
        onViewContributions: () => _navigateTo(3),
        onViewExpenses: () => _navigateTo(4),
        onViewLedger: () => _navigateTo(5),
        onViewReports: () => _navigateTo(6),
      ),
      const GlobalSearchScreen(),
      const FundsScreen(),
      const ContributionsScreen(),
      const ExpensesScreen(),
      const LedgerScreen(
        key: ValueKey('transactions'),
        initialFilter: 'All',
        title: 'Transactions',
        subtitle: 'Every entry is hash-linked and verified for transparency.',
      ),
      const ReportsScreen(),
      const ActivityHistoryScreen(),
      const NotificationsScreen(),
      ProfileScreen(session: widget.session),
      SettingsScreen(
        session: widget.session,
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
        onLogout: widget.onLogout,
      ),
    ];

    final body = AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.025),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<int>(_selectedIndex),
        child: screens[_selectedIndex],
      ),
    );

    if (useDrawer) {
      return Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Open navigation menu',
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          title: Text(currentLabel),
          actions: [
            IconButton(
              tooltip: 'Toggle theme',
              onPressed: widget.onToggleTheme,
              icon: Icon(
                widget.isDarkMode
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                color: isDark ? AppColors.skyBright : AppColors.navy,
              ),
            ),
          ],
        ),
        drawer: Drawer(
          width: 264,
          backgroundColor:
              isDark ? AppColors.darkSurface : AppColors.lightSurface,
          child: AppSidebar(
            session: widget.session,
            selectedIndex: _selectedIndex,
            isCollapsed: false,
            showCollapseToggle: false,
            onSelect: _navigateTo,
            onToggleCollapse: () {},
            onLogout: _confirmLogout,
          ),
        ),
        body: body,
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      body: Row(
        children: [
          AppSidebar(
            session: widget.session,
            selectedIndex: _selectedIndex,
            isCollapsed: isCollapsed,
            onSelect: _navigateTo,
            onToggleCollapse: () {
              setState(() => _userCollapsedOverride = !isCollapsed);
            },
            onLogout: _confirmLogout,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
