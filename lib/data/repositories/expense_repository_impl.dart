import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/expense.dart';
import '../local/hive_service.dart';
import 'expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final Box<Expense> _box = HiveService.expensesBox;

  @override
  Future<List<Expense>> getAllExpenses() async {
    return _box.values.toList();
  }

  @override
  Future<Expense?> getExpenseById(String id) async {
    try {
      return _box.values.firstWhere((e) => e.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> addExpense(Expense expense) async {
    await _box.add(expense);
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    final key = _box.keys.firstWhere(
      (k) => _box.get(k)?.id == expense.id,
      orElse: () => null,
    );
    if (key != null) {
      await _box.put(key, expense);
    }
  }

  @override
  Future<void> deleteExpense(String id) async {
    final key = _box.keys.firstWhere(
      (k) => _box.get(k)?.id == id,
      orElse: () => null,
    );
    if (key != null) {
      await _box.delete(key);
    }
  }

  @override
  Stream<List<Expense>> watchExpenses() async* {
    yield _box.values.toList();
    await for (final _ in _box.watch()) {
      yield _box.values.toList();
    }
  }
}

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepositoryImpl();
});
