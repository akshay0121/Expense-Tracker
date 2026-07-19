import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/models/expense.dart';
import '../../../data/repositories/expense_repository_impl.dart';

class ExpenseFormController
    extends AutoDisposeFamilyAsyncNotifier<void, String?> {
  @override
  Future<void> build(String? arg) async {
    // Initializing doesn't need to load anything specific unless we want to prepopulate from a draft
    // The UI will fetch the expense directly if it's editing.
  }

  Future<void> saveExpense(Expense expense, {bool isEditing = false}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(expenseRepositoryProvider);
      if (isEditing) {
        await repository.updateExpense(expense);
      } else {
        await repository.addExpense(expense);
      }
    });
  }
}

final expenseFormControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ExpenseFormController, void, String?>(ExpenseFormController.new);
