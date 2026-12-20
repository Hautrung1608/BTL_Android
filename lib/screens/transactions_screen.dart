import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_transaction.dart';
import '../models/category.dart';
import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import 'add_edit_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  TxType? _filter; // null = tất cả

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<AppTransaction> _filtered(TransactionProvider p) {
    final q = _query.trim().toLowerCase();
    return p.monthTransactions.where((t) {
      if (_filter != null && t.type != _filter) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          t.note.toLowerCase().contains(q) ||
          t.category.name.toLowerCase().contains(q);
    }).toList();
  }

  /// Gom giao dịch theo ngày (danh sách đã sắp xếp giảm dần theo ngày).
  Map<DateTime, List<AppTransaction>> _groupByDay(List<AppTransaction> list) {
    final groups = <DateTime, List<AppTransaction>>{};
    for (final t in list) {
      final day = DateTime(t.date.year, t.date.month, t.date.day);
      groups.putIfAbsent(day, () => []).add(t);
    }
    return groups;
  }

  Future<void> _onDismissed(AppTransaction tx) async {
    final p = context.read<TransactionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    await p.delete(tx.id!);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Đã xóa "${tx.displayTitle}"'),
        action: SnackBarAction(label: 'Hoàn tác', onPressed: () => p.add(tx)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    final list = _filtered(p);
    final groups = _groupByDay(list);

    return Scaffold(
      appBar: AppBar(title: const Text('Giao dịch')),
      body: Column(
        children: [
          const MonthSelector(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Tìm theo tiêu đề, ghi chú, danh mục...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      ),
                filled: true,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                _chip('Tất cả', null),
                const SizedBox(width: 8),
                _chip('Chi tiêu', TxType.expense),
                const SizedBox(width: 8),
                _chip('Thu nhập', TxType.income),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const SingleChildScrollView(
                    child: EmptyState(
                      icon: Icons.search_off,
                      message: 'Không có giao dịch phù hợp',
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 96),
                    children: [
                      for (final entry in groups.entries) ...[
                        _DayHeader(day: entry.key, items: entry.value),
                        for (final tx in entry.value)
                          Dismissible(
                            key: ValueKey(tx.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Theme.of(context).colorScheme.error,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            confirmDismiss: (_) => showConfirmDialog(
                              context,
                              title: 'Xóa giao dịch?',
                              message: 'Bạn có chắc muốn xóa "${tx.displayTitle}"?',
                            ),
                            onDismissed: (_) => _onDismissed(tx),
                            child: TransactionTile(
                              tx: tx,
                              onTap: () => openTransactionForm(context, tx: tx),
                            ),
                          ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, TxType? value) => ChoiceChip(
        label: Text(label),
        selected: _filter == value,
        onSelected: (_) => setState(() => _filter = value),
      );
}

class _DayHeader extends StatelessWidget {
  final DateTime day;
  final List<AppTransaction> items;

  const _DayHeader({required this.day, required this.items});

  @override
  Widget build(BuildContext context) {
    final net = items.fold(
        0.0, (sum, t) => sum + (t.isIncome ? t.amount : -t.amount));
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(Fmt.dayHeader(day), style: style)),
          Text('${net >= 0 ? '+' : '-'}${Fmt.money(net.abs())}', style: style),
        ],
      ),
    );
  }
}
