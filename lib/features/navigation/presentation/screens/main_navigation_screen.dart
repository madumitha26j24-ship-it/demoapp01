import 'package:flutter/material.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../expenses/presentation/screens/add_expense_screen.dart';
import '../../../history/presentation/screens/history_screen.dart';
import '../../../home/data/models/trip_expense.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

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

  @override
  void initState() {
    super.initState();
    _loadSavedExpenses();
  }

  Future<void> _loadSavedExpenses() async {
    final saved = await LocalStorageService.instance.loadExpenses();
    if (!mounted || saved.isEmpty) return;
    setState(() {
      _expenses
        ..clear()
        ..addAll(saved);
    });
  }

  void _addExpense(TripExpense expense) {
    setState(() {
      _expenses.insert(0, expense);
      _currentIndex = 0;
    });
    LocalStorageService.instance.saveExpenses(_expenses);
  }

  void _deleteExpense(int index) {
    setState(() => _expenses.removeAt(index));
    LocalStorageService.instance.saveExpenses(_expenses);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Expense deleted'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      AddExpenseScreen(onAddExpense: _addExpense),
      HistoryScreen(
        expenses: _expenses,
        onDeleteExpense: _deleteExpense,
      ),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Add',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
