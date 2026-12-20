import 'package:expense_manager/models/app_transaction.dart';
import 'package:expense_manager/models/category.dart';
import 'package:expense_manager/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseAmount bỏ dấu phân cách hàng nghìn', () {
    expect(Fmt.parseAmount('1.500.000'), 1500000);
    expect(Fmt.parseAmount(''), 0);
  });

  test('AppTransaction toMap/fromMap giữ nguyên dữ liệu', () {
    final tx = AppTransaction(
      id: 7,
      title: 'Cơm trưa',
      amount: 45000,
      type: TxType.expense,
      categoryId: 'food',
      date: DateTime(2026, 12, 20, 12, 30),
      note: 'Quán gần trường',
    );
    final copy = AppTransaction.fromMap(tx.toMap());
    expect(copy.id, 7);
    expect(copy.title, 'Cơm trưa');
    expect(copy.amount, 45000);
    expect(copy.type, TxType.expense);
    expect(copy.category.name, 'Ăn uống');
    expect(copy.date, tx.date);
    expect(copy.note, 'Quán gần trường');
  });

  test('Danh mục không tồn tại trả về "Khác"', () {
    expect(Categories.byId('khong_ton_tai').id, 'other_expense');
  });
}
