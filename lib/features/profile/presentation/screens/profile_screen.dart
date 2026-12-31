import 'package:flutter/material.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../auth/presentation/screens/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _handleLogout(BuildContext context) {
    AuthService.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = AuthService.instance.currentUser;
    final displayName = user?.name ?? 'Traveler';
    final displayEmail = user?.email ?? 'guest@tripfee.com';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.primaryLight,
                child: const Icon(
                  Icons.person_outline,
                  size: 40,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 16),
              Text(displayName, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(displayEmail, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 32),
              Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.account_balance_wallet_outlined),
                      title: const Text('Currency'),
                      trailing: Text('USD (\$)', style: theme.textTheme.bodyMedium),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.notifications_outlined),
                      title: const Text('Notifications'),
                      trailing: Text('On', style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              AppButton(
                label: 'Logout',
                icon: Icons.logout_rounded,
                variant: AppButtonVariant.outlined,
                onPressed: () => _handleLogout(context),
                expand: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
