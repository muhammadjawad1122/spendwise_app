import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/screen_header.dart';
import '../widgets/settings_row.dart';
import 'categories_screen.dart';
import 'change_password_screen.dart';
import 'currency_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to log in again.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Log out',
                  style: TextStyle(color: AppColors.expense))),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<AuthProvider>().logout();
    }
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Column(
      children: [
        ScreenHeader(
          title: 'Profile',
          bottom: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Text(user?.initials ?? '?',
                      style: const TextStyle(
                          color: AppColors.teal,
                          fontSize: 18,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? '',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600)),
                      Text(user?.email ?? '', style: AppText.headerSub),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            children: [
              SettingsRow(
                title: 'Edit profile',
                showChevron: true,
                onTap: () => _open(context, const EditProfileScreen()),
              ),
              SettingsRow(
                title: 'Currency',
                value: user?.currency ?? 'PKR',
                showChevron: true,
                onTap: () => _open(context, const CurrencyScreen()),
              ),
              SettingsRow(
                title: 'Categories',
                value: 'Manage',
                showChevron: true,
                onTap: () => _open(context, const CategoriesScreen()),
              ),
              SettingsRow(
                title: 'Change password',
                showChevron: true,
                onTap: () => _open(context, const ChangePasswordScreen()),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => _confirmLogout(context),
                child: const Text('Log out',
                    style: TextStyle(
                        color: AppColors.expense,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
