import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/models/expense.dart';
import '../../domain/models/expense_category.dart';

class HiveService {
  static const String expensesBoxName = 'expenses';
  static const String settingsBoxName = 'settings';

  static Future<void> initHive() async {
    // Register Adapters
    Hive.registerAdapter(ExpenseAdapter());
    Hive.registerAdapter(ExpenseCategoryAdapter());
    Hive.registerAdapter(ExpenseSourceAdapter());

    // Open Boxes
    final box = await Hive.openBox<Expense>(expensesBoxName);
    await Hive.openBox(settingsBoxName);

    // Inject Dummy Data if empty
    if (box.isEmpty) {
      final dummyExpenses = [
        Expense(
          merchantName: 'Zomato',
          amount: 450.00,
          date: DateTime.now().subtract(const Duration(hours: 2)),
          category: ExpenseCategory.food,
        ),
        Expense(
          merchantName: 'Swiggy Instamart',
          amount: 320.00,
          date: DateTime.now().subtract(const Duration(hours: 5)),
          category: ExpenseCategory.food,
        ),
        Expense(
          merchantName: 'Uber',
          amount: 285.50,
          date: DateTime.now().subtract(const Duration(days: 1)),
          category: ExpenseCategory.travel,
        ),
        Expense(
          merchantName: 'Myntra',
          amount: 2499.00,
          date: DateTime.now().subtract(const Duration(days: 2)),
          category: ExpenseCategory.shopping,
        ),
        Expense(
          merchantName: 'Netflix',
          amount: 199.00,
          date: DateTime.now().subtract(const Duration(days: 3)),
          category: ExpenseCategory.entertainment,
        ),
        Expense(
          merchantName: 'Jio Recharge',
          amount: 749.00,
          date: DateTime.now().subtract(const Duration(days: 5)),
          category: ExpenseCategory.utilities,
        ),
        Expense(
          merchantName: 'Amazon India',
          amount: 1250.00,
          date: DateTime.now().subtract(const Duration(days: 8)),
          category: ExpenseCategory.shopping,
        ),
        Expense(
          merchantName: 'BookMyShow',
          amount: 850.00,
          date: DateTime.now().subtract(const Duration(days: 10)),
          category: ExpenseCategory.entertainment,
        ),
      ];

      for (final expense in dummyExpenses) {
        await box.put(expense.id, expense);
      }
    }
  }

  static Box<Expense> get expensesBox => Hive.box<Expense>(expensesBoxName);
}
