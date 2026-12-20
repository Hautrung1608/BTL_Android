import 'package:flutter/material.dart';

/// Loại giao dịch: chi tiêu hoặc thu nhập.
enum TxType { expense, income }

/// Danh mục giao dịch (cố định trong ứng dụng).
class TxCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final TxType type;

  const TxCategory(this.id, this.name, this.icon, this.color, this.type);
}

class Categories {
  Categories._();

  static const List<TxCategory> all = [
    // Chi tiêu
    TxCategory('food', 'Ăn uống', Icons.restaurant, Color(0xFFEF6C00), TxType.expense),
    TxCategory('transport', 'Di chuyển', Icons.directions_car, Color(0xFF1E88E5), TxType.expense),
    TxCategory('shopping', 'Mua sắm', Icons.shopping_bag, Color(0xFFD81B60), TxType.expense),
    TxCategory('bills', 'Hóa đơn', Icons.receipt_long, Color(0xFF6D4C41), TxType.expense),
    TxCategory('housing', 'Nhà ở', Icons.home_work, Color(0xFF00838F), TxType.expense),
    TxCategory('entertainment', 'Giải trí', Icons.movie, Color(0xFF8E24AA), TxType.expense),
    TxCategory('health', 'Sức khỏe', Icons.local_hospital, Color(0xFFE53935), TxType.expense),
    TxCategory('education', 'Học tập', Icons.school, Color(0xFF3949AB), TxType.expense),
    TxCategory('other_expense', 'Khác', Icons.more_horiz, Color(0xFF757575), TxType.expense),
    // Thu nhập
    TxCategory('salary', 'Lương', Icons.payments, Color(0xFF43A047), TxType.income),
    TxCategory('bonus', 'Thưởng', Icons.card_giftcard, Color(0xFF00897B), TxType.income),
    TxCategory('investment', 'Đầu tư', Icons.trending_up, Color(0xFF7CB342), TxType.income),
    TxCategory('part_time', 'Làm thêm', Icons.work_outline, Color(0xFFF9A825), TxType.income),
    TxCategory('other_income', 'Khác', Icons.attach_money, Color(0xFF546E7A), TxType.income),
  ];

  static List<TxCategory> byType(TxType type) =>
      all.where((c) => c.type == type).toList();

  static TxCategory byId(String id) => all.firstWhere(
        (c) => c.id == id,
        orElse: () => all.firstWhere((c) => c.id == 'other_expense'),
      );
}
