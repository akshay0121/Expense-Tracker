import '../../../domain/models/expense.dart';
import '../../../domain/models/expense_category.dart';

class ExpenseAnalyticsService {
  final List<Expense> expenses;

  ExpenseAnalyticsService(this.expenses);

  double get totalSpending {
    return expenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  Map<ExpenseCategory, double> get categoryBreakdown {
    final breakdown = <ExpenseCategory, double>{};
    for (final e in expenses) {
      breakdown[e.category] = (breakdown[e.category] ?? 0.0) + e.amount;
    }
    return breakdown;
  }

  List<Expense> get largestExpenses {
    final sorted = List<Expense>.from(expenses)
      ..sort((a, b) => b.amount.compareTo(a.amount));
    return sorted.take(5).toList();
  }
}
