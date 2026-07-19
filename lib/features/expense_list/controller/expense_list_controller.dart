import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/models/expense.dart';
import '../../../data/repositories/expense_repository_impl.dart';
import 'package:hive_flutter/hive_flutter.dart';

final monthlyLimitProvider = NotifierProvider<MonthlyLimitNotifier, double>(() {
  return MonthlyLimitNotifier();
});

class MonthlyLimitNotifier extends Notifier<double> {
  @override
  double build() {
    final box = Hive.box('settings');
    return box.get('monthly_limit', defaultValue: 15000.0) as double;
  }

  void updateLimit(double newLimit) {
    state = newLimit;
    Hive.box('settings').put('monthly_limit', newLimit);
  }
}

final expenseListProvider = StreamProvider<List<Expense>>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return repository.watchExpenses();
});

class ExpenseListController extends Notifier<void> {
  @override
  void build() {}

  Future<void> deleteExpense(String id) async {
    final repository = ref.read(expenseRepositoryProvider);
    await repository.deleteExpense(id);
  }
}

final expenseListControllerProvider = NotifierProvider<ExpenseListController, void>(() {
  return ExpenseListController();
});
