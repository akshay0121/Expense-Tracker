import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

enum ExpenseCategory {
  food,
  shopping,
  travel,
  utilities,
  entertainment,
  others;

  String get label {
    switch (this) {
      case ExpenseCategory.food:
        return 'Food & Dining';
      case ExpenseCategory.shopping:
        return 'Shopping';
      case ExpenseCategory.travel:
        return 'Transportation';
      case ExpenseCategory.utilities:
        return 'Utilities';
      case ExpenseCategory.entertainment:
        return 'Entertainment';
      case ExpenseCategory.others:
        return 'Others';
    }
  }

  IconData get icon {
    switch (this) {
      case ExpenseCategory.food:
        return LucideIcons.pizza;
      case ExpenseCategory.shopping:
        return LucideIcons.shopping_bag;
      case ExpenseCategory.travel:
        return LucideIcons.car;
      case ExpenseCategory.utilities:
        return LucideIcons.zap;
      case ExpenseCategory.entertainment:
        return LucideIcons.ticket;
      case ExpenseCategory.others:
        return LucideIcons.wallet;
    }
  }

  Color get color {
    switch (this) {
      case ExpenseCategory.food:
        return const Color(0xFFF97316); // Orange
      case ExpenseCategory.shopping:
        return const Color(0xFFEAB308); // Yellow
      case ExpenseCategory.travel:
        return const Color(0xFF3B82F6); // Blue
      case ExpenseCategory.utilities:
        return const Color(0xFF10B981); // Green
      case ExpenseCategory.entertainment:
        return const Color(0xFF8B5CF6); // Purple
      case ExpenseCategory.others:
        return const Color(0xFF64748B); // Slate
    }
  }
}
