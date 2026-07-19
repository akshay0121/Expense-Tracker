import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/insights_repository.dart';
import '../../../data/repositories/expense_repository_impl.dart';
import '../../../domain/models/expense.dart';
import '../../expense_list/controller/expense_list_controller.dart';

final insightsFilterProvider = StateProvider<String>((ref) => 'This Month');

final insightsControllerProvider = FutureProvider((ref) async {
  final filter = ref.watch(insightsFilterProvider);
  final expensesAsync = ref.watch(expenseListProvider);
  final allExpenses = expensesAsync.value ?? [];
  
  List<Expense> filteredExpenses = allExpenses;
  final now = DateTime.now();
  
  if (filter == 'Today') {
    filteredExpenses = allExpenses.where((e) => 
      e.date.year == now.year && e.date.month == now.month && e.date.day == now.day).toList();
  } else if (filter == 'This Week') {
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    filteredExpenses = allExpenses.where((e) => e.date.isAfter(startOfWeek)).toList();
  } else if (filter == 'This Month') {
    filteredExpenses = allExpenses.where((e) => e.date.year == now.year && e.date.month == now.month).toList();
  } else if (filter == 'This Year') {
    filteredExpenses = allExpenses.where((e) => e.date.year == now.year).toList();
  }
  
  final insightsRepo = InsightsRepository();
  return await insightsRepo.generateInsights(filteredExpenses);
});
