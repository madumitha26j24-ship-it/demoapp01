import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../data/models/office_visit.dart';

class OfficeVisitDetailScreen extends StatefulWidget {
  const OfficeVisitDetailScreen({
    super.key,
    required this.visit,
    required this.onUpdate,
    this.onDelete,
  });

  final OfficeVisit visit;
  final ValueChanged<OfficeVisit> onUpdate;
  final VoidCallback? onDelete;

  @override
  State<OfficeVisitDetailScreen> createState() =>
      _OfficeVisitDetailScreenState();
}

class _OfficeVisitDetailScreenState extends State<OfficeVisitDetailScreen> {
  late OfficeVisit _visit;

  @override
  void initState() {
    super.initState();
    _visit = widget.visit;
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _showEditDialog() async {
    final busCtrl = TextEditingController(text: _visit.busCost.toString());
    final trainCtrl = TextEditingController(text: _visit.trainCost.toString());
    final taxiCtrl = TextEditingController(text: _visit.taxiCost.toString());
    final foodCtrl = TextEditingController(text: _visit.foodCost.toString());
    final accCtrl =
        TextEditingController(text: _visit.accommodationCost.toString());
    final miscCtrl =
        TextEditingController(text: _visit.miscellaneousCost.toString());
    final otherCtrl = TextEditingController(text: _visit.otherCost.toString());

    double parse(TextEditingController c) =>
        double.tryParse(c.text.trim()) ?? 0;

    final formKey = GlobalKey<FormState>();

    final updated = await showDialog<OfficeVisit>(
      context: context,
      builder: (context) {
        Widget field(String label, TextEditingController controller) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextFormField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: Validators.nonNegativeAmount,
              decoration: InputDecoration(
                labelText: label,
                prefixText: '\$ ',
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          );
        }

        return AlertDialog(
          title: const Text('Edit Expenses'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  field('Bus', busCtrl),
                  field('Train', trainCtrl),
                  field('Taxi', taxiCtrl),
                  field('Food', foodCtrl),
                  field('Accommodation', accCtrl),
                  field('Miscellaneous', miscCtrl),
                  field('Other', otherCtrl),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final edited = OfficeVisit(
                  id: _visit.id,
                  name: _visit.name,
                  destination: _visit.destination,
                  date: _visit.date,
                  busCost: parse(busCtrl),
                  trainCost: parse(trainCtrl),
                  taxiCost: parse(taxiCtrl),
                  foodCost: parse(foodCtrl),
                  accommodationCost: parse(accCtrl),
                  miscellaneousCost: parse(miscCtrl),
                  otherCost: parse(otherCtrl),
                );
                Navigator.of(context).pop(edited);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    busCtrl.dispose();
    trainCtrl.dispose();
    taxiCtrl.dispose();
    foodCtrl.dispose();
    accCtrl.dispose();
    miscCtrl.dispose();
    otherCtrl.dispose();

    if (updated != null && mounted) {
      setState(() => _visit = updated);
      widget.onUpdate(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Expenses updated'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Visit'),
        content: Text(
          'Are you sure you want to delete "${_visit.name}"? This action cannot be undone.',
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

    if (confirmed == true && mounted) {
      widget.onDelete?.call();
      Navigator.of(context).pop();
    }
  }

  Widget _detailRow(ThemeData theme, IconData icon, String label, double cost) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
          Text(
            '\$${cost.toStringAsFixed(2)}',
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit Details'),
        actions: [
          IconButton(
            onPressed: _showEditDialog,
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Expenses',
          ),
          if (widget.onDelete != null)
            IconButton(
              onPressed: _confirmDelete,
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              tooltip: 'Delete Visit',
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _visit.name,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_visit.destination} • ${_formatDate(_visit.date)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Total: \$${_visit.totalCost.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Expense Breakdown', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    _detailRow(
                      theme,
                      Icons.directions_bus_outlined,
                      'Bus',
                      _visit.busCost,
                    ),
                    const Divider(height: 1),
                    _detailRow(
                      theme,
                      Icons.train_outlined,
                      'Train',
                      _visit.trainCost,
                    ),
                    const Divider(height: 1),
                    _detailRow(
                      theme,
                      Icons.local_taxi_outlined,
                      'Taxi',
                      _visit.taxiCost,
                    ),
                    const Divider(height: 1),
                    _detailRow(
                      theme,
                      Icons.restaurant_outlined,
                      'Food Expenses',
                      _visit.foodCost,
                    ),
                    const Divider(height: 1),
                    _detailRow(
                      theme,
                      Icons.hotel_outlined,
                      'Accommodation',
                      _visit.accommodationCost,
                    ),
                    const Divider(height: 1),
                    _detailRow(
                      theme,
                      Icons.category_outlined,
                      'Miscellaneous',
                      _visit.miscellaneousCost,
                    ),
                    const Divider(height: 1),
                    _detailRow(
                      theme,
                      Icons.receipt_long_outlined,
                      'Other',
                      _visit.otherCost,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Edit Expenses',
              icon: Icons.edit_outlined,
              onPressed: _showEditDialog,
              expand: true,
            ),
          ],
        ),
      ),
    );
  }
}
