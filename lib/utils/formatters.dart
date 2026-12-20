import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Các hàm định dạng tiền tệ, ngày tháng.
class Fmt {
  Fmt._();

  static final NumberFormat _currency =
      NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0);
  static final NumberFormat _group = NumberFormat('#,###', 'vi_VN');

  static String money(double value) => _currency.format(value);

  static String groupDigits(int value) => _group.format(value);

  /// Chuyển chuỗi "1.500.000" thành 1500000.
  static double parseAmount(String text) =>
      double.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  static String date(DateTime d) => DateFormat('dd/MM/yyyy').format(d);

  static String month(DateTime d) => 'Tháng ${d.month}/${d.year}';

  static String dayHeader(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Hôm nay';
    if (diff == 1) return 'Hôm qua';
    final weekday = DateFormat('EEEE', 'vi_VN').format(d);
    return '${weekday[0].toUpperCase()}${weekday.substring(1)}, ${DateFormat('dd/MM').format(d)}';
  }
}

/// Tự động thêm dấu chấm phân cách hàng nghìn khi nhập số tiền.
class ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return TextEditingValue.empty;
    if (digits.length > 13) return oldValue;
    final text = Fmt.groupDigits(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
