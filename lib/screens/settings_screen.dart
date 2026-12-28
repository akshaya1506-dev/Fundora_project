import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/date_formatter.dart';
import '../models/auth_session.dart';
import '../widgets/responsive_layout.dart';

enum _UserRole { admin, member }

/// Comprehensive Settings screen covering account preferences, Admin /
/// Community Member roles, privacy, notification toggles, and logout.
class SettingsScreen extends StatefulWidget {
  final AuthSession session;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onLogout;

  const SettingsScreen({
    super.key,
    required this.session,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onLogout,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  _UserRole _selectedRole = _UserRole.admin;
  String _currency = 'USD (\$)';
  String _language = 'English';

  // Privacy toggles
  bool _publicContributorName = true;
  bool _requireReceiptVerification = true;
  bool _showHashAuditDetails = true;

  // Notification toggles
  bool _notifyContributions = true;
  bool _notifyExpenses = true;
  bool _notifyFundUpdates = true;
  bool _notifyAnnouncements = false;

  Future<void> _confirmLogout() async {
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;
    final iconColor = isDark ? AppColors.skyBright : AppColors.azure;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 16, bottom: 32),
        child: ResponsiveContainer(
          maxWidth: 820,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Settings', style: textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Manage account preferences, roles, privacy, and notifications.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 18),

              // Active session banner
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.heroCardGradient,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: const Color(0x30FFFFFF),
                      child: Text(
                        widget.session.fullName.isNotEmpty
                            ? widget.session.fullName[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  widget.session.fullName,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0x30FFFFFF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _selectedRole == _UserRole.admin
                                      ? 'Admin'
                                      : 'Member',
                                  style: const TextStyle(
                                    color: AppColors.skyBright,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.session.email}  •  ${widget.session.communityName}',
                            style: textTheme.bodySmall?.copyWith(
                              color: const Color(0xFFD6EAFF),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Session expires ${DateFormatter.shortDate(widget.session.expiresAt)}',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.skyBright,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // 1. Account Preferences
              _SectionTitle(title: 'Account Preferences'),
              _CardGroup(
                surface: surface,
                border: border,
                children: [
                  SwitchListTile(
                    value: widget.isDarkMode,
                    onChanged: (_) => widget.onToggleTheme(),
                    secondary: Icon(
                      widget.isDarkMode
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: iconColor,
                    ),
                    title: Text('Dark Mode', style: textTheme.titleMedium),
                    subtitle: Text(
                      'Switch between light and deep navy themes',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  Divider(height: 1, color: border),
                  ListTile(
                    leading: Icon(Icons.currency_exchange_rounded,
                        color: iconColor),
                    title: Text('Display Currency',
                        style: textTheme.titleMedium),
                    trailing: DropdownButton<String>(
                      value: _currency,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(
                            value: 'USD (\$)', child: Text('USD (\$)')),
                        DropdownMenuItem(
                            value: 'INR (₹)', child: Text('INR (₹)')),
                        DropdownMenuItem(
                            value: 'EUR (€)', child: Text('EUR (€)')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _currency = v);
                      },
                    ),
                  ),
                  Divider(height: 1, color: border),
                  ListTile(
                    leading: Icon(Icons.language_rounded, color: iconColor),
                    title: Text('Language', style: textTheme.titleMedium),
                    trailing: DropdownButton<String>(
                      value: _language,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(
                            value: 'English', child: Text('English')),
                        DropdownMenuItem(
                            value: 'Hindi', child: Text('Hindi')),
                        DropdownMenuItem(
                            value: 'Spanish', child: Text('Spanish')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _language = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 2. Role & Access Control
              _SectionTitle(title: 'Role & Access Control'),
              _CardGroup(
                surface: surface,
                border: border,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SegmentedButton<_UserRole>(
                          segments: const [
                            ButtonSegment(
                              value: _UserRole.admin,
                              icon: Icon(Icons.admin_panel_settings_outlined),
                              label: Text('Admin'),
                            ),
                            ButtonSegment(
                              value: _UserRole.member,
                              icon: Icon(Icons.groups_outlined),
                              label: Text('Community Member'),
                            ),
                          ],
                          selected: {_selectedRole},
                          onSelectionChanged: (selection) {
                            setState(() => _selectedRole = selection.first);
                          },
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _selectedRole == _UserRole.admin
                              ? 'Admin Permissions'
                              : 'Community Member Permissions',
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _selectedRole == _UserRole.admin
                              ? '• Create, edit, and archive community funds\n'
                                  '• Verify or flag expense receipts\n'
                                  '• Export official PDF & CSV audit reports\n'
                                  '• Publish community announcements'
                              : '• View all public funds, balances, and progress\n'
                                  '• Inspect contribution & expense receipts\n'
                                  '• Vote on funding proposals & verify hash chains\n'
                                  '• Receive transparency alerts and announcements',
                          style: textTheme.bodySmall?.copyWith(height: 1.55),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 3. Privacy & Transparency
              _SectionTitle(title: 'Privacy & Transparency'),
              _CardGroup(
                surface: surface,
                border: border,
                children: [
                  SwitchListTile(
                    value: _publicContributorName,
                    onChanged: (v) =>
                        setState(() => _publicContributorName = v),
                    secondary: Icon(Icons.visibility_outlined, color: iconColor),
                    title: Text('Show Name on Public Ledger',
                        style: textTheme.titleMedium),
                    subtitle: Text(
                      'Display contributor names instead of anonymous IDs',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  Divider(height: 1, color: border),
                  SwitchListTile(
                    value: _requireReceiptVerification,
                    onChanged: (v) =>
                        setState(() => _requireReceiptVerification = v),
                    secondary: Icon(Icons.verified_user_outlined,
                        color: iconColor),
                    title: Text('Require Receipt Verification',
                        style: textTheme.titleMedium),
                    subtitle: Text(
                      'Flag expenses lacking an attached invoice receipt',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  Divider(height: 1, color: border),
                  SwitchListTile(
                    value: _showHashAuditDetails,
                    onChanged: (v) =>
                        setState(() => _showHashAuditDetails = v),
                    secondary: Icon(Icons.link_rounded, color: iconColor),
                    title: Text('Show Hash-Chain Details',
                        style: textTheme.titleMedium),
                    subtitle: Text(
                      'Display entry hashes on ledger and report screens',
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 4. Notifications
              _SectionTitle(title: 'Notification Preferences'),
              _CardGroup(
                surface: surface,
                border: border,
                children: [
                  SwitchListTile(
                    value: _notifyContributions,
                    onChanged: (v) =>
                        setState(() => _notifyContributions = v),
                    secondary:
                        Icon(Icons.south_west_rounded, color: iconColor),
                    title: Text('Contributions', style: textTheme.titleMedium),
                    subtitle: Text(
                      'Alert when new dues, grants, or donations arrive',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  Divider(height: 1, color: border),
                  SwitchListTile(
                    value: _notifyExpenses,
                    onChanged: (v) => setState(() => _notifyExpenses = v),
                    secondary: Icon(Icons.north_east_rounded, color: iconColor),
                    title: Text('Expenses', style: textTheme.titleMedium),
                    subtitle: Text(
                      'Alert when expenses are submitted or verified',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  Divider(height: 1, color: border),
                  SwitchListTile(
                    value: _notifyFundUpdates,
                    onChanged: (v) => setState(() => _notifyFundUpdates = v),
                    secondary: Icon(Icons.account_balance_wallet_outlined,
                        color: iconColor),
                    title: Text('Fund Updates', style: textTheme.titleMedium),
                    subtitle: Text(
                      'Target milestones, edits, and archive changes',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  Divider(height: 1, color: border),
                  SwitchListTile(
                    value: _notifyAnnouncements,
                    onChanged: (v) =>
                        setState(() => _notifyAnnouncements = v),
                    secondary: Icon(Icons.campaign_outlined, color: iconColor),
                    title: Text('Community Announcements',
                        style: textTheme.titleMedium),
                    subtitle: Text(
                      'Town hall meetings and governance updates',
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 5. System & Session
              _SectionTitle(title: 'System & Session'),
              _CardGroup(
                surface: surface,
                border: border,
                children: [
                  ListTile(
                    leading: Icon(Icons.dns_rounded, color: iconColor),
                    title: Text('C++ Backend Engine',
                        style: textTheme.titleMedium),
                    subtitle: Text(
                      'Offline-first local ledger active • API ready at localhost:8080',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  Divider(height: 1, color: border),
                  ListTile(
                    leading:
                        Icon(Icons.info_outline_rounded, color: iconColor),
                    title: Text('About Fundora', style: textTheme.titleMedium),
                    subtitle: Text(
                      'Community Fund Transparency • v1.0.0',
                      style: textTheme.bodySmall,
                    ),
                  ),
                  Divider(height: 1, color: border),
                  ListTile(
                    onTap: _confirmLogout,
                    leading: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.outflow,
                    ),
                    title: Text(
                      'Log Out',
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.outflow,
                      ),
                    ),
                    subtitle: Text(
                      'Invalidate active session and return to sign-in',
                      style: textTheme.bodySmall,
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

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _CardGroup extends StatelessWidget {
  final Color surface;
  final Color border;
  final List<Widget> children;

  const _CardGroup({
    required this.surface,
    required this.border,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(children: children),
    );
  }
}
