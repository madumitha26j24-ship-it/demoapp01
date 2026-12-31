import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../../data/models/trip_expense.dart';
import '../widgets/expense_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<TripExpense> _expenses = [
    TripExpense(
      id: '1',
      title: 'Airport Taxi',
      category: 'Transport',
      amount: 32.50,
      date: DateTime(2026, 12, 31),
    ),
    TripExpense(
      id: '2',
      title: 'Hotel Booking',
      category: 'Stay',
      amount: 145.00,
      date: DateTime(2026, 12, 31),
    ),
    TripExpense(
      id: '3',
      title: 'Lunch',
      category: 'Food',
      amount: 18.75,
      date: DateTime(2026, 12, 31),
    ),
  ];

  double get _totalAmount =>
      _expenses.fold(0, (sum, item) => sum + item.amount);

  double _totalForCategory(String category) {
    return _expenses
        .where((e) => e.category.toLowerCase() == category.toLowerCase())
        .fold(0, (sum, item) => sum + item.amount);
  }

  void _showComingSoon(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleLogout() {
    AuthService.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget _buildSummaryTile({
    required ThemeData theme,
    required String label,
    required double amount,
    required IconData icon,
  }) {
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                '\$${amount.toStringAsFixed(0)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userName = AuthService.instance.currentUser?.name ?? 'Traveler';

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            onPressed: () => _showComingSoon('Settings coming soon'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
          ),
          IconButton(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Welcome back, $userName!',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Here is your trip expense summary for today.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Trip Fees',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${_totalAmount.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_expenses.length} recorded expenses',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildSummaryTile(
                  theme: theme,
                  label: 'Transport',
                  amount: _totalForCategory('Transport'),
                  icon: Icons.directions_car_outlined,
                ),
                const SizedBox(width: 10),
                _buildSummaryTile(
                  theme: theme,
                  label: 'Stay',
                  amount: _totalForCategory('Stay'),
                  icon: Icons.hotel_outlined,
                ),
                const SizedBox(width: 10),
                _buildSummaryTile(
                  theme: theme,
                  label: 'Food',
                  amount: _totalForCategory('Food'),
                  icon: Icons.restaurant_outlined,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Add Fee',
                    icon: Icons.add,
                    onPressed: () => _showComingSoon('Add fee coming soon'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'Split Bill',
                    icon: Icons.group_outlined,
                    variant: AppButtonVariant.outlined,
                    onPressed: () => _showComingSoon('Split bill coming soon'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Expenses',
                  style: theme.textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: () => _showComingSoon('Full history coming soon'),
                  child: const Text('See All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._expenses.map((expense) => ExpenseCard(expense: expense)),
          ],
        ),
      ),
    );
  }
}
