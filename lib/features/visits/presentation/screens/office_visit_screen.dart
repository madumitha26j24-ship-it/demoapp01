import 'package:flutter/material.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../data/models/office_visit.dart';
import 'office_visit_detail_screen.dart';

class OfficeVisitScreen extends StatefulWidget {
  const OfficeVisitScreen({super.key});

  @override
  State<OfficeVisitScreen> createState() => _OfficeVisitScreenState();
}

class _OfficeVisitScreenState extends State<OfficeVisitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _destinationController = TextEditingController();
  final _busCostController = TextEditingController();
  final _trainCostController = TextEditingController();
  final _taxiCostController = TextEditingController();
  final _foodCostController = TextEditingController();
  final _accommodationCostController = TextEditingController();
  final _miscellaneousCostController = TextEditingController();
  final _otherCostController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  final List<OfficeVisit> _visits = [];

  @override
  void initState() {
    super.initState();
    _loadSavedVisits();
  }

  Future<void> _loadSavedVisits() async {
    final saved = await LocalStorageService.instance.loadOfficeVisits();
    if (!mounted || saved.isEmpty) return;
    setState(() {
      _visits
        ..clear()
        ..addAll(saved);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _destinationController.dispose();
    _busCostController.dispose();
    _trainCostController.dispose();
    _taxiCostController.dispose();
    _foodCostController.dispose();
    _accommodationCostController.dispose();
    _miscellaneousCostController.dispose();
    _otherCostController.dispose();
    super.dispose();
  }

  double _parseCost(TextEditingController controller) {
    return double.tryParse(controller.text.trim()) ?? 0;
  }

  double get _totalTravelCost =>
      _parseCost(_busCostController) +
      _parseCost(_trainCostController) +
      _parseCost(_taxiCostController) +
      _parseCost(_foodCostController) +
      _parseCost(_accommodationCostController) +
      _parseCost(_miscellaneousCostController) +
      _parseCost(_otherCostController);

  double get _grandTotalSavedVisits =>
      _visits.fold(0, (sum, visit) => sum + visit.totalCost);

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _handleSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final visit = OfficeVisit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      destination: _destinationController.text.trim(),
      date: _selectedDate,
      busCost: _parseCost(_busCostController),
      trainCost: _parseCost(_trainCostController),
      taxiCost: _parseCost(_taxiCostController),
      foodCost: _parseCost(_foodCostController),
      accommodationCost: _parseCost(_accommodationCostController),
      miscellaneousCost: _parseCost(_miscellaneousCostController),
      otherCost: _parseCost(_otherCostController),
    );

    setState(() {
      _visits.insert(0, visit);
      _nameController.clear();
      _destinationController.clear();
      _busCostController.clear();
      _trainCostController.clear();
      _taxiCostController.clear();
      _foodCostController.clear();
      _accommodationCostController.clear();
      _miscellaneousCostController.clear();
      _otherCostController.clear();
      _selectedDate = DateTime.now();
    });
    LocalStorageService.instance.saveOfficeVisits(_visits);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Office visit saved'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  InputDecoration _decoration(String label, String hint, IconData icon) {
    final borderColor = Theme.of(context).colorScheme.outlineVariant;

    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, size: 20),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  Widget _costField(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      decoration: _decoration(label, '0.00', icon),
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (trimmed.isEmpty) return null;
        final parsed = double.tryParse(trimmed);
        if (parsed == null || parsed < 0) {
          return 'Invalid amount';
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Office Visit')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: _decoration(
                      'Visit Name',
                      'e.g. Client Meeting',
                      Icons.business_center_outlined,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter the office visit name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _destinationController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: _decoration(
                      'Destination',
                      'e.g. Bengaluru Office',
                      Icons.location_on_outlined,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter the destination';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: _decoration(
                        'Date',
                        'Select visit date',
                        Icons.calendar_today_outlined,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDate(_selectedDate),
                            style: theme.textTheme.bodyLarge,
                          ),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Travel Costs', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _costField(
                          'Bus',
                          _busCostController,
                          Icons.directions_bus_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _costField(
                          'Train',
                          _trainCostController,
                          Icons.train_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _costField(
                          'Taxi',
                          _taxiCostController,
                          Icons.local_taxi_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _costField(
                          'Other',
                          _otherCostController,
                          Icons.receipt_long_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _costField(
                    'Food Expenses',
                    _foodCostController,
                    Icons.restaurant_outlined,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _costField(
                          'Accommodation',
                          _accommodationCostController,
                          Icons.hotel_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _costField(
                          'Miscellaneous',
                          _miscellaneousCostController,
                          Icons.category_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Office Visit Expenses',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        Text(
                          '\$${_totalTravelCost.toStringAsFixed(2)}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    label: 'Save Office Visit',
                    icon: Icons.check_rounded,
                    onPressed: _handleSave,
                    expand: true,
                  ),
                ],
              ),
            ),
            if (_visits.isNotEmpty) ...[
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Saved Visits',
                    style: theme.textTheme.titleLarge,
                  ),
                  Text(
                    'Grand Total: \$${_grandTotalSavedVisits.toStringAsFixed(2)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ..._visits.asMap().entries.map(
                (entry) {
                  final index = entry.key;
                  final visit = entry.value;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OfficeVisitDetailScreen(
                              visit: visit,
                              onUpdate: (updated) {
                                setState(() => _visits[index] = updated);
                                LocalStorageService.instance
                                    .saveOfficeVisits(_visits);
                              },
                              onDelete: () {
                                setState(() => _visits.removeAt(index));
                                LocalStorageService.instance
                                    .saveOfficeVisits(_visits);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Office visit deleted'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        foregroundColor: theme.colorScheme.onPrimaryContainer,
                        child: const Icon(Icons.location_city_outlined),
                      ),
                      title: Text(
                        visit.name,
                        style: theme.textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        '${visit.destination} • ${_formatDate(visit.date)}',
                      ),
                      trailing: Text(
                        '\$${visit.totalCost.toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
