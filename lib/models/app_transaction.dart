import 'category.dart';

/// Một giao dịch thu/chi.
class AppTransaction {
  final int? id;
  final String title;
  final double amount;
  final TxType type;
  final String categoryId;
  final DateTime date;
  final String note;

  const AppTransaction({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.date,
    this.note = '',
  });

  TxCategory get category => Categories.byId(categoryId);

  bool get isIncome => type == TxType.income;

  /// Tên hiển thị: tiêu đề nếu có, nếu không thì dùng tên danh mục.
  String get displayTitle => title.trim().isEmpty ? category.name : title;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'amount': amount,
        'type': type.name,
        'category_id': categoryId,
        'date': date.millisecondsSinceEpoch,
        'note': note,
      };

  factory AppTransaction.fromMap(Map<String, Object?> map) => AppTransaction(
        id: map['id'] as int?,
        title: (map['title'] as String?) ?? '',
        amount: (map['amount'] as num).toDouble(),
        type: TxType.values.byName(map['type'] as String),
        categoryId: map['category_id'] as String,
        date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
        note: (map['note'] as String?) ?? '',
      );

  AppTransaction copyWith({
    int? id,
    String? title,
    double? amount,
    TxType? type,
    String? categoryId,
    DateTime? date,
    String? note,
  }) =>
      AppTransaction(
        id: id ?? this.id,
        title: title ?? this.title,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        categoryId: categoryId ?? this.categoryId,
        date: date ?? this.date,
        note: note ?? this.note,
      );
}
