import 'package:flutter/material.dart';
import '../../../home/data/models/trip_expense.dart';
import '../../../home/presentation/widgets/expense_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.expenses,
  });

  final List<TripExpense> expenses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Expense History')),
      body: SafeArea(
        child: expenses.isEmpty
            ? Center(
                child: Text(
                  'No expenses recorded yet.',
                  style: theme.textTheme.bodyMedium,
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: expenses.length,
                itemBuilder: (context, index) {
                  return ExpenseCard(expense: expenses[index]);
                },
              ),
      ),
    );
  }
}
