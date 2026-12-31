import 'package:flutter/material.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/office_visit.dart';
import 'office_visit_detail_screen.dart';

class SavedOfficeVisitsScreen extends StatefulWidget {
  const SavedOfficeVisitsScreen({super.key});

  @override
  State<SavedOfficeVisitsScreen> createState() =>
      _SavedOfficeVisitsScreenState();
}

class _SavedOfficeVisitsScreenState extends State<SavedOfficeVisitsScreen> {
  final List<OfficeVisit> _visits = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVisits();
  }

  Future<void> _loadVisits() async {
    final saved = await LocalStorageService.instance.loadOfficeVisits();
    if (!mounted) return;
    setState(() {
      _visits
        ..clear()
        ..addAll(saved);
      _isLoading = false;
    });
  }

  double get _grandTotal =>
      _visits.fold(0, (sum, visit) => sum + visit.totalCost);

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Office Visits')),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _visits.isEmpty
                ? Center(
                    child: Text(
                      'No office visits saved yet.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                : ListView(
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
                              'Total Saved Visit Expenses',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: Colors.white.withOpacity(0.85),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '\$${_grandTotal.toStringAsFixed(2)}',
                              style: theme.textTheme.headlineLarge?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_visits.length} saved office visit${_visits.length == 1 ? '' : 's'}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      ..._visits.asMap().entries.map((entry) {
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
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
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
                              backgroundColor:
                                  theme.colorScheme.primaryContainer,
                              foregroundColor:
                                  theme.colorScheme.onPrimaryContainer,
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
                      }),
                    ],
                  ),
      ),
    );
  }
}
