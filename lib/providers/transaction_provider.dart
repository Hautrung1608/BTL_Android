import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/database_helper.dart';
import '../models/app_transaction.dart';
import '../models/category.dart';

/// Quản lý trạng thái giao dịch, tháng đang xem và ngân sách.
class TransactionProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  static const _budgetKey = 'monthly_budget';

  List<AppTransaction> _all = [];
  bool _loading = true;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  double _budget = 0;

  bool get isLoading => _loading;
  DateTime get month => _month;
  double get monthlyBudget => _budget;
  List<AppTransaction> get allTransactions => List.unmodifiable(_all);

  bool get isCurrentMonth {
    final now = DateTime.now();
    return _month.year == now.year && _month.month == now.month;
  }

  // ---------------------------------------------------------------- tải dữ liệu
  Future<void> load() async {
    _all = await _db.getAll();
    final prefs = await SharedPreferences.getInstance();
    _budget = prefs.getDouble(_budgetKey) ?? 0;
    _loading = false;
    notifyListeners();
  }

  // ------------------------------------------------------------- tính toán
  bool _inMonth(DateTime d) => d.year == _month.year && d.month == _month.month;

  List<AppTransaction> get monthTransactions =>
      _all.where((t) => _inMonth(t.date)).toList();

  double _sum(Iterable<AppTransaction> list, TxType type) => list
      .where((t) => t.type == type)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get monthIncome => _sum(monthTransactions, TxType.income);
  double get monthExpense => _sum(monthTransactions, TxType.expense);
  double get monthBalance => monthIncome - monthExpense;
  double get totalBalance =>
      _sum(_all, TxType.income) - _sum(_all, TxType.expense);

  /// Tổng tiền theo danh mục trong tháng, sắp xếp giảm dần.
  Map<TxCategory, double> categoryTotals(TxType type) {
    final totals = <String, double>{};
    for (final t in monthTransactions.where((t) => t.type == type)) {
      totals[t.categoryId] = (totals[t.categoryId] ?? 0) + t.amount;
    }
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return {for (final e in entries) Categories.byId(e.key): e.value};
  }

  /// Tổng tiền theo từng ngày trong tháng (index 0 = ngày 1).
  List<double> dailyTotals(TxType type) {
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final result = List<double>.filled(days, 0);
    for (final t in monthTransactions.where((t) => t.type == type)) {
      result[t.date.day - 1] += t.amount;
    }
    return result;
  }

  // ------------------------------------------------------------- điều hướng tháng
  void previousMonth() {
    _month = DateTime(_month.year, _month.month - 1);
    notifyListeners();
  }

  void nextMonth() {
    _month = DateTime(_month.year, _month.month + 1);
    notifyListeners();
  }

  void goToCurrentMonth() {
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    notifyListeners();
  }

  // ------------------------------------------------------------- CRUD
  void _sort() => _all.sort((a, b) => b.date.compareTo(a.date));

  Future<void> add(AppTransaction tx) async {
    final id = await _db.insert(tx);
    _all.add(tx.copyWith(id: id));
    _sort();
    notifyListeners();
  }

  Future<void> update(AppTransaction tx) async {
    await _db.update(tx);
    final index = _all.indexWhere((t) => t.id == tx.id);
    if (index != -1) _all[index] = tx;
    _sort();
    notifyListeners();
  }

  /// Xóa khỏi bộ nhớ trước (để Dismissible không lỗi), sau đó xóa trong DB.
  Future<void> delete(int id) async {
    _all.removeWhere((t) => t.id == id);
    notifyListeners();
    await _db.delete(id);
  }

  Future<void> deleteAll() async {
    await _db.deleteAll();
    _all = [];
    notifyListeners();
  }

  Future<void> setBudget(double value) async {
    _budget = value < 0 ? 0 : value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_budgetKey, _budget);
    notifyListeners();
  }

  /// Sinh dữ liệu mẫu cho tháng hiện tại và tháng trước (phục vụ demo).
  Future<void> addSampleData() async {
    final rnd = Random();
    final now = DateTime.now();
    final samples = <AppTransaction>[];
    const expenseSamples = {
      'food': ['Ăn sáng', 'Cơm trưa', 'Trà sữa', 'Đi chợ'],
      'transport': ['Đổ xăng', 'Grab', 'Gửi xe'],
      'shopping': ['Mua áo', 'Shopee', 'Giày thể thao'],
      'bills': ['Tiền điện', 'Tiền nước', 'Internet'],
      'entertainment': ['Xem phim', 'Cà phê bạn bè'],
      'education': ['Mua sách', 'Học phí khóa học'],
      'health': ['Mua thuốc'],
    };

    for (var m = 0; m < 2; m++) {
      final monthStart = DateTime(now.year, now.month - m);
      final maxDay = m == 0
          ? now.day
          : DateUtils.getDaysInMonth(monthStart.year, monthStart.month);

      samples.add(AppTransaction(
        title: 'Lương tháng ${monthStart.month}',
        amount: 12000000,
        type: TxType.income,
        categoryId: 'salary',
        date: DateTime(monthStart.year, monthStart.month, 1, 9),
      ));
      samples.add(AppTransaction(
        title: 'Dạy kèm',
        amount: (rnd.nextInt(5) + 1) * 500000,
        type: TxType.income,
        categoryId: 'part_time',
        date: DateTime(monthStart.year, monthStart.month,
            1 + rnd.nextInt(maxDay), 19),
      ));

      for (var i = 0; i < 18; i++) {
        final catId =
            expenseSamples.keys.elementAt(rnd.nextInt(expenseSamples.length));
        final titles = expenseSamples[catId]!;
        samples.add(AppTransaction(
          title: titles[rnd.nextInt(titles.length)],
          amount: ((rnd.nextInt(40) + 2) * 10000).toDouble(),
          type: TxType.expense,
          categoryId: catId,
          date: DateTime(monthStart.year, monthStart.month,
              1 + rnd.nextInt(maxDay), 7 + rnd.nextInt(14)),
        ));
      }
    }

    final ids = await _db.insertMany(samples);
    for (var i = 0; i < samples.length; i++) {
      _all.add(samples[i].copyWith(id: ids[i]));
    }
    _sort();
    notifyListeners();
  }
}
