import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/models/expense.dart';
import '../../../data/repositories/expense_repository_impl.dart';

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
