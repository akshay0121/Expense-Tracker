import 'package:hive/hive.dart';
import 'expense_category.dart';
import 'package:uuid/uuid.dart';

enum ExpenseSource { manual, aiScanned }

class ExpenseSourceAdapter extends TypeAdapter<ExpenseSource> {
  @override
  final int typeId = 2;

  @override
  ExpenseSource read(BinaryReader reader) {
    return ExpenseSource.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, ExpenseSource obj) {
    writer.writeByte(obj.index);
  }
}

class ExpenseCategoryAdapter extends TypeAdapter<ExpenseCategory> {
  @override
  final int typeId = 1;

  @override
  ExpenseCategory read(BinaryReader reader) {
    return ExpenseCategory.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, ExpenseCategory obj) {
    writer.writeByte(obj.index);
  }
}

class Expense extends HiveObject {
  String id;
  String merchantName;
  double amount;
  DateTime date;
  ExpenseCategory category;
  String? note;
  String? receiptImagePath;
  ExpenseSource source;
  DateTime createdAt;
  DateTime updatedAt;

  Expense({
    String? id,
    required this.merchantName,
    required this.amount,
    required this.date,
    required this.category,
    this.note,
    this.receiptImagePath,
    this.source = ExpenseSource.manual,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Expense copyWith({
    String? merchantName,
    double? amount,
    DateTime? date,
    ExpenseCategory? category,
    String? note,
    String? receiptImagePath,
    ExpenseSource? source,
  }) {
    return Expense(
      id: id,
      merchantName: merchantName ?? this.merchantName,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
      note: note ?? this.note,
      receiptImagePath: receiptImagePath ?? this.receiptImagePath,
      source: source ?? this.source,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

class ExpenseAdapter extends TypeAdapter<Expense> {
  @override
  final int typeId = 0;

  @override
  Expense read(BinaryReader reader) {
    return Expense(
      id: reader.readString(),
      merchantName: reader.readString(),
      amount: reader.readDouble(),
      date: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      category: reader.read(),
      note: reader.readBool() ? reader.readString() : null,
      receiptImagePath: reader.readBool() ? reader.readString() : null,
      source: reader.read(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, Expense obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.merchantName);
    writer.writeDouble(obj.amount);
    writer.writeInt(obj.date.millisecondsSinceEpoch);
    writer.write(obj.category);
    
    writer.writeBool(obj.note != null);
    if (obj.note != null) writer.writeString(obj.note!);
    
    writer.writeBool(obj.receiptImagePath != null);
    if (obj.receiptImagePath != null) writer.writeString(obj.receiptImagePath!);
    
    writer.write(obj.source);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.updatedAt.millisecondsSinceEpoch);
  }
}
