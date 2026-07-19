import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'dart:typed_data';
import '../../../domain/models/expense_category.dart';

class ScannedReceiptData {
  final String? merchantName;
  final double? amount;
  final DateTime? date;
  final ExpenseCategory? category;
  final String rawResponse;

  ScannedReceiptData({
    this.merchantName,
    this.amount,
    this.date,
    this.category,
    required this.rawResponse,
  });
}

class GeminiService {
  final GenerativeModel _model;

  GeminiService()
      : _model = GenerativeModel(
          model: 'gemini-3.1-flash-lite',
          apiKey: dotenv.env['GEMINI_API_KEY'] ?? '',
        );

  Future<ScannedReceiptData> scanReceipt(List<int> imageBytes, String mimeType) async {
    final prompt = TextPart(
        'Extract the following details from this receipt. Return ONLY a valid JSON object '
        'with these exact keys: "merchantName" (string), "amount" (number), '
        '"date" (YYYY-MM-DD format string), and "category" (string). '
        'The category MUST be one of: food, shopping, travel, utilities, entertainment, others. '
        'If you cannot find a value, use null.');

    final imagePart = DataPart(mimeType, Uint8List.fromList(imageBytes));

    try {
      final response = await _model.generateContent([
        Content.multi([prompt, imagePart])
      ]);

      final rawText = response.text ?? '';
      
      // Clean up markdown code block if present
      final jsonString = rawText.replaceAll('```json', '').replaceAll('```', '').trim();
      
      final Map<String, dynamic> data = jsonDecode(jsonString);

      ExpenseCategory? category;
      if (data['category'] != null) {
        try {
          category = ExpenseCategory.values.firstWhere(
            (e) => e.name.toLowerCase() == data['category'].toString().toLowerCase(),
            orElse: () => ExpenseCategory.others,
          );
        } catch (_) {}
      }

      return ScannedReceiptData(
        merchantName: data['merchantName']?.toString(),
        amount: (data['amount'] as num?)?.toDouble(),
        date: data['date'] != null ? DateTime.tryParse(data['date']) : null,
        category: category,
        rawResponse: rawText,
      );
    } catch (e) {
      return ScannedReceiptData(rawResponse: 'Error parsing receipt: $e');
    }
  }
}
