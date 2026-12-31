import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../home/data/models/trip_expense.dart';
import '../../../home/presentation/widgets/expense_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.expenses,
    this.onDeleteExpense,
  });

  final List<TripExpense> expenses;
  final ValueChanged<int>? onDeleteExpense;

  Future<void> _confirmDelete(
    BuildContext context,
    int index,
    TripExpense expense,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text(
          'Are you sure you want to delete "${expense.title}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      onDeleteExpense?.call(index);
    }
  }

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
                  final expense = expenses[index];
                  return GestureDetector(
                    onLongPress: onDeleteExpense != null
                        ? () => _confirmDelete(context, index, expense)
                        : null,
                    child: ExpenseCard(expense: expense),
                  );
                },
              ),
      ),
    );
  }
}
