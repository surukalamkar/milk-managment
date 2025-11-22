import 'package:milkmanagment/models/index.dart';
import 'database_service.dart';

class BillingService {
  final DatabaseService _dbService = DatabaseService();

  Future<double> getDailyTotal(String vendorId, DateTime date) async {
    final entries = await _dbService.getMilkEntriesByDate(date);
    return entries
        .where((e) => e.vendorId == vendorId)
        .fold<double>(0.0, (sum, entry) => sum + entry.totalAmount);
  }

  Future<double> getWeeklyTotal(String vendorId, DateTime startDate, DateTime endDate) async {
    final entries = await _dbService.getMilkEntriesInDateRange(startDate, endDate);
    return entries
        .where((e) => e.vendorId == vendorId)
        .fold<double>(0.0, (sum, entry) => sum + entry.totalAmount);
  }

  Future<double> getMonthlyTotal(String vendorId, int year, int month) async {
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);
    return getWeeklyTotal(vendorId, firstDay, lastDay);
  }

  Future<double> getDailyLiters(String vendorId, DateTime date) async {
    final entries = await _dbService.getMilkEntriesByDate(date);
    return entries
        .where((e) => e.vendorId == vendorId)
        .fold<double>(0.0, (sum, entry) => sum + entry.liters);
  }

  Future<double> getWeeklyLiters(String vendorId, DateTime startDate, DateTime endDate) async {
    final entries = await _dbService.getMilkEntriesInDateRange(startDate, endDate);
    return entries
        .where((e) => e.vendorId == vendorId)
        .fold<double>(0.0, (sum, entry) => sum + entry.liters);
  }

  Future<double> getMonthlyLiters(String vendorId, int year, int month) async {
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);
    return getWeeklyLiters(vendorId, firstDay, lastDay);
  }

  Future<Map<MilkType, double>> getMilkTypeBreakdown(
    String vendorId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final entries = await _dbService.getMilkEntriesInDateRange(startDate, endDate);
    final breakdown = <MilkType, double>{};
    for (final milkType in MilkType.values) {
      breakdown[milkType] = entries
          .where((e) => e.vendorId == vendorId && e.milkType == milkType)
          .fold<double>(0.0, (sum, entry) => sum + entry.liters);
    }
    return breakdown;
  }

  Future<Map<MilkType, double>> getMilkTypeAmountBreakdown(
    String vendorId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final entries = await _dbService.getMilkEntriesInDateRange(startDate, endDate);
    final breakdown = <MilkType, double>{};
    for (final milkType in MilkType.values) {
      breakdown[milkType] = entries
          .where((e) => e.vendorId == vendorId && e.milkType == milkType)
          .fold<double>(0.0, (sum, entry) => sum + entry.totalAmount);
    }
    return breakdown;
  }

  Future<List<MilkEntry>> getInvoiceEntries(
    String vendorId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final entries = await _dbService.getMilkEntriesInDateRange(startDate, endDate);
    return entries.where((e) => e.vendorId == vendorId).toList();
  }

  Future<double> getTotalAmount(List<MilkEntry> entries) async {
    return entries.fold<double>(0.0, (sum, entry) => sum + entry.totalAmount);
  }

  Future<double> getTotalLiters(List<MilkEntry> entries) async {
    return entries.fold<double>(0.0, (sum, entry) => sum + entry.liters);
  }
}
