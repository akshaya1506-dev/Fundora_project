import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/validators.dart';
import '../models/auth_session.dart';
import '../widgets/responsive_layout.dart';

/// Interactive User Profile page with avatar picker, personal details,
/// edit profile dialog, and validated change password flow.
class ProfileScreen extends StatefulWidget {
  final AuthSession session;

  const ProfileScreen({
    super.key,
    required this.session,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String _fullName;
  late String _communityName;
  String _phone = '+1 (555) 234-8910';
  String _bio = 'Community member committed to transparent fund governance.';
  int _avatarPaletteIndex = 0;

  static const List<List<Color>> _avatarPalettes = [
    [Color(0xFF0284C7), Color(0xFF38BDF8)],
    [Color(0xFF0B2144), Color(0xFF1E498A)],
    [Color(0xFF0F766E), Color(0xFF14B8A6)],
    [Color(0xFF4338CA), Color(0xFF818CF8)],
  ];

  @override
  void initState() {
    super.initState();
    _fullName = widget.session.fullName;
    _communityName = widget.session.communityName;
  }

  String get _initials {
    final parts =
        _fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _openAvatarPicker() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor:
              isDark ? AppColors.darkSurface : AppColors.lightSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text('Choose Profile Picture Style'),
          content: Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < _avatarPalettes.length; i++)
                InkWell(
                  borderRadius: BorderRadius.circular(40),
                  onTap: () {
                    setState(() => _avatarPaletteIndex = i);
                    Navigator.of(dialogContext).pop();
                  },
                  child: Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: _avatarPalettes[i],
                      ),
                      border: Border.all(
                        color: i == _avatarPaletteIndex
                            ? AppColors.skyBright
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openEditProfileDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: _fullName);
    final communityCtrl = TextEditingController(text: _communityName);
    final phoneCtrl = TextEditingController(text: _phone);
    final bioCtrl = TextEditingController(text: _bio);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor:
              isDark ? AppColors.darkSurface : AppColors.lightSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text('Edit Profile'),
          content: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: Validators.validateName,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: communityCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Community Name',
                        prefixIcon: Icon(Icons.apartment_rounded),
                      ),
                      validator: Validators.validateCommunityName,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: bioCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Short Bio',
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
                foregroundColor: isDark ? AppColors.navyDeep : Colors.white,
              ),
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                setState(() {
                  _fullName = nameCtrl.text.trim();
                  _communityName = communityCtrl.text.trim();
                  _phone = phoneCtrl.text.trim();
                  _bio = bioCtrl.text.trim();
                });
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text('Profile details updated.'),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    ).whenComplete(() {
      nameCtrl.dispose();
      communityCtrl.dispose();
      phoneCtrl.dispose();
      bioCtrl.dispose();
    });
  }

  Future<void> _openChangePasswordDialog() async {
    final formKey = GlobalKey<FormState>();
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    var obscureCurrent = true;
    var obscureNew = true;
    var obscureConfirm = true;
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
              title: const Text('Change Password'),
              content: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: currentCtrl,
                          obscureText: obscureCurrent,
                          decoration: InputDecoration(
                            labelText: 'Current Password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setDialogState(
                                  () => obscureCurrent = !obscureCurrent,
                                );
                              },
                              icon: Icon(
                                obscureCurrent
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: Validators.validateLoginPassword,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: newCtrl,
                          obscureText: obscureNew,
                          decoration: InputDecoration(
                            labelText: 'New Password',
                            prefixIcon: const Icon(Icons.lock_reset_rounded),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setDialogState(() => obscureNew = !obscureNew);
                              },
                              icon: Icon(
                                obscureNew
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: Validators.validateNewPassword,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: confirmCtrl,
                          obscureText: obscureConfirm,
                          decoration: InputDecoration(
                            labelText: 'Confirm New Password',
                            prefixIcon: const Icon(Icons.verified_user_outlined),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setDialogState(
                                  () => obscureConfirm = !obscureConfirm,
                                );
                              },
                              icon: Icon(
                                obscureConfirm
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: (v) =>
                              Validators.validateConfirmPassword(v, newCtrl.text),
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
                    Navigator.of(dialogContext).pop();
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(
                          'Password validated. Connect the C++ backend to persist updates.',
                        ),
                      ),
                    );
                  },
                  child: const Text('Update Password'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(() {
      currentCtrl.dispose();
      newCtrl.dispose();
      confirmCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 16, bottom: 28),
        child: ResponsiveContainer(
          maxWidth: 820,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('User Profile', style: textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Manage your profile picture, personal details, and account security.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 18),

              // Profile header card with editable avatar
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: AppColors.heroCardGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Wrap(
                  spacing: 18,
                  runSpacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: _avatarPalettes[_avatarPaletteIndex],
                            ),
                            border: Border.all(
                              color: Colors.white,
                              width: 2.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: InkWell(
                            onTap: _openAvatarPicker,
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: AppColors.sky,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 15,
                                color: AppColors.navyDeep,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _fullName,
                          style: textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.session.email,
                          style: textTheme.bodySmall?.copyWith(
                            color: const Color(0xFFD6EAFF),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            FilledButton.icon(
                              onPressed: _openEditProfileDialog,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0x2EFFFFFF),
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 16),
                              label: const Text('Edit Profile'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _openChangePasswordDialog,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.skyBright,
                                side: const BorderSide(
                                  color: AppColors.skyBright,
                                ),
                              ),
                              icon: const Icon(Icons.lock_reset_rounded,
                                  size: 16),
                              label: const Text('Change Password'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Personal details card
              Container(
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: border),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.person_outline_rounded,
                        color: isDark ? AppColors.skyBright : AppColors.azure,
                      ),
                      title: Text('Full Name', style: textTheme.titleSmall),
                      subtitle: Text(_fullName, style: textTheme.bodyMedium),
                    ),
                    Divider(height: 1, color: border),
                    ListTile(
                      leading: Icon(
                        Icons.mail_outline_rounded,
                        color: isDark ? AppColors.skyBright : AppColors.azure,
                      ),
                      title: Text('Email Address', style: textTheme.titleSmall),
                      subtitle: Text(
                        widget.session.email,
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    Divider(height: 1, color: border),
                    ListTile(
                      leading: Icon(
                        Icons.apartment_rounded,
                        color: isDark ? AppColors.skyBright : AppColors.azure,
                      ),
                      title: Text('Community', style: textTheme.titleSmall),
                      subtitle:
                          Text(_communityName, style: textTheme.bodyMedium),
                    ),
                    Divider(height: 1, color: border),
                    ListTile(
                      leading: Icon(
                        Icons.phone_outlined,
                        color: isDark ? AppColors.skyBright : AppColors.azure,
                      ),
                      title: Text('Phone', style: textTheme.titleSmall),
                      subtitle: Text(_phone, style: textTheme.bodyMedium),
                    ),
                    Divider(height: 1, color: border),
                    ListTile(
                      leading: Icon(
                        Icons.notes_rounded,
                        color: isDark ? AppColors.skyBright : AppColors.azure,
                      ),
                      title: Text('Bio', style: textTheme.titleSmall),
                      subtitle: Text(_bio, style: textTheme.bodyMedium),
                    ),
                    Divider(height: 1, color: border),
                    ListTile(
                      leading: Icon(
                        Icons.badge_outlined,
                        color: isDark ? AppColors.skyBright : AppColors.azure,
                      ),
                      title: Text('Member ID', style: textTheme.titleSmall),
                      subtitle: Text(
                        widget.session.userId,
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    Divider(height: 1, color: border),
                    ListTile(
                      leading: Icon(
                        Icons.schedule_rounded,
                        color: isDark ? AppColors.skyBright : AppColors.azure,
                      ),
                      title: Text(
                        'Session Expires',
                        style: textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        DateFormatter.shortDate(widget.session.expiresAt),
                        style: textTheme.bodyMedium,
                      ),
                    ),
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
