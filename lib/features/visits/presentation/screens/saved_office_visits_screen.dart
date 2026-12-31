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
  final _searchController = TextEditingController();
  String _query = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVisits();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  List<MapEntry<int, OfficeVisit>> get _filteredVisits {
    final q = _query.trim().toLowerCase();
    return _visits.asMap().entries.where((entry) {
      if (q.isEmpty) return true;
      final visit = entry.value;
      return visit.name.toLowerCase().contains(q) ||
          visit.destination.toLowerCase().contains(q) ||
          _formatDate(visit.date).contains(q);
    }).toList();
  }

  double get _grandTotal =>
      _filteredVisits.fold(0, (sum, entry) => sum + entry.value.totalCost);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filteredVisits;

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
                      TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          hintText: 'Search by name, destination, or date',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                  icon: const Icon(Icons.close, size: 20),
                                )
                              : null,
                          filled: true,
                          fillColor: theme.colorScheme.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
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
                              _query.isEmpty
                                  ? 'Total Saved Visit Expenses'
                                  : 'Filtered Visit Expenses',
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
                              '${filtered.length} office visit${filtered.length == 1 ? '' : 's'}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (filtered.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text(
                              'No matching office visits found.',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        )
                      else
                        ...filtered.map((entry) {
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
                                        setState(
                                          () => _visits[index] = updated,
                                        );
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
                                            content:
                                                Text('Office visit deleted'),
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
