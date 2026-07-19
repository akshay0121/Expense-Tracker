import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'dart:convert';
import '../../../domain/models/expense.dart';
import '../../../domain/models/expense_category.dart';
import '../../../domain/services/expense_analytics_service.dart';

class SpendingInsight {
  final double totalSpending;
  final Map<ExpenseCategory, double> categoryBreakdown;
  final List<Expense> largestExpenses;
  final String trendSummary;
  final List<String> recommendations;

  SpendingInsight({
    required this.totalSpending,
    required this.categoryBreakdown,
    required this.largestExpenses,
    required this.trendSummary,
    required this.recommendations,
  });
}

class InsightsRepository {
  final GenerativeModel _model;

  InsightsRepository()
    : _model = GenerativeModel(
        model: 'gemini-3.1-flash-lite',
        apiKey: dotenv.env['GEMINI_API_KEY'] ?? '',
      );

  Future<SpendingInsight> generateInsights(List<Expense> expenses) async {
    final analytics = ExpenseAnalyticsService(expenses);

    final total = analytics.totalSpending;
    final breakdown = analytics.categoryBreakdown;
    final largest = analytics.largestExpenses;

    if (total == 0) {
      return SpendingInsight(
        totalSpending: 0,
        categoryBreakdown: {},
        largestExpenses: [],
        trendSummary: 'You have no spending data yet.',
        recommendations: ['Start adding expenses to see insights!'],
      );
    }

    final breakdownStr = breakdown.entries
        .map((e) => '${e.key.label}: ${e.value}')
        .join(', ');

    final prompt =
        'Analyze this spending data and provide a concise natural-language '
        'summary of spending trends and a list of actionable recommendations.\n'
        'Total Spent: ₹$total\n'
        'Category Breakdown: $breakdownStr\n\n'
        'CRITICAL: Always format all monetary amounts using the Indian Rupee symbol (₹) instead of \$. Do not use \$.\n\n'
        'Return ONLY a valid JSON object with two keys: "trendSummary" (string) '
        'and "recommendations" (list of strings).';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final rawText = response.text ?? '';

      final jsonString = rawText
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      final Map<String, dynamic> data = jsonDecode(jsonString);

      return SpendingInsight(
        totalSpending: total,
        categoryBreakdown: breakdown,
        largestExpenses: largest,
        trendSummary:
            data['trendSummary']?.toString() ?? 'Trend analysis unavailable.',
        recommendations:
            (data['recommendations'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
      );
    } catch (e) {
      print('GEMINI INSIGHTS ERROR: $e');
      return SpendingInsight(
        totalSpending: total,
        categoryBreakdown: breakdown,
        largestExpenses: largest,
        trendSummary:
            'Could not generate AI insights at this time. (API Key missing or error)',
        recommendations: [
          'Please configure your Gemini API key in the .env file.',
        ],
      );
    }
  }
}
