import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/home/data/models/trip_expense.dart';
import '../../features/visits/data/models/office_visit.dart';

class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  static const String _expensesKey = 'tripfee_expenses';
  static const String _officeVisitsKey = 'tripfee_office_visits';

  Future<void> saveExpenses(List<TripExpense> expenses) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(expenses.map((e) => e.toJson()).toList());
    await prefs.setString(_expensesKey, encoded);
  }

  Future<List<TripExpense>> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_expensesKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => TripExpense.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveOfficeVisits(List<OfficeVisit> visits) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(visits.map((v) => v.toJson()).toList());
    await prefs.setString(_officeVisitsKey, encoded);
  }

  Future<List<OfficeVisit>> loadOfficeVisits() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_officeVisitsKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => OfficeVisit.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
