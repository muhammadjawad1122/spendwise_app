import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum TxType { income, expense }

/// Picks an emoji for a category name (the backend only stores name, type, color).
String categoryEmoji(String name, bool isIncome) {
  final n = name.toLowerCase();
  if (n.contains('food') || n.contains('dining')) return '🍔';
  if (n.contains('transport')) return '🚌';
  if (n.contains('shop')) return '🛍';
  if (n.contains('bill') || n.contains('utilit')) return '💡';
  if (n.contains('entertain')) return '🎬';
  if (n.contains('health')) return '💊';
  if (n.contains('educat')) return '🎓';
  if (n.contains('rent')) return '🏠';
  if (n.contains('salary')) return '💼';
  if (n.contains('freelanc')) return '💻';
  if (n.contains('business')) return '🏪';
  if (n.contains('invest')) return '📈';
  return isIncome ? '💵' : '💸';
}

/// Converts "#RRGGBB" from the backend into a Flutter Color.
Color colorFromHex(dynamic value) {
  var hex = (value ?? '').toString().replaceAll('#', '').trim();
  if (hex.length == 6) hex = 'FF$hex';
  final parsed = int.tryParse(hex, radix: 16);
  return parsed == null ? AppColors.slate : Color(parsed);
}

class SpendCategory {
  final String id;
  final String name;
  final String emoji;
  final Color color;
  final bool isIncome;
  final bool isDefault; // default categories cannot be changed
  final String colorHex; // e.g. "#FF6384" (empty for sample data)

  const SpendCategory(
    this.name,
    this.emoji,
    this.color, {
    this.id = '',
    this.isIncome = false,
    this.isDefault = false,
    this.colorHex = '',
  });

  factory SpendCategory.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? '').toString();
    final isIncome = (json['type'] ?? 'expense').toString() == 'income';
    return SpendCategory(
      name,
      categoryEmoji(name, isIncome),
      colorFromHex(json['color']),
      id: (json['_id'] ?? '').toString(),
      isIncome: isIncome,
      isDefault: json['isDefault'] == true,
      colorHex: (json['color'] ?? '').toString(),
    );
  }
}

class TransactionItem {
  final String id;
  final String title;
  final SpendCategory category;
  final double amount;
  final TxType type;
  final DateTime date;
  final String note;
  final String? emoji; // optional icon that overrides the category icon

  const TransactionItem({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
    required this.date,
    this.note = '',
    this.emoji,
  });

  /// Builds a transaction from the backend JSON.
  /// The backend sends categoryId already expanded: { _id, name, type, color }.
  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    final cat = json['categoryId'];
    final category = cat is Map
        ? SpendCategory.fromJson(Map<String, dynamic>.from(cat))
        : const SpendCategory('Unknown', '💸', AppColors.slate);
    final note = (json['note'] ?? '').toString();
    final isIncome = (json['type'] ?? 'expense').toString() == 'income';
    return TransactionItem(
      id: (json['_id'] ?? '').toString(),
      title: note.isNotEmpty ? note : category.name,
      category: category,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      type: isIncome ? TxType.income : TxType.expense,
      date: DateTime.tryParse((json['date'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
      note: note,
    );
  }

  bool get isIncome => type == TxType.income;
  String get icon => emoji ?? category.emoji;
}
