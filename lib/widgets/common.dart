import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_transaction.dart';
import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';

/// Màu dùng chung cho thu nhập / chi tiêu.
const incomeColor = Color(0xFF2E7D32);
const expenseColor = Color(0xFFC62828);

/// Thanh chọn tháng: ‹ Tháng 12/2026 ›
class MonthSelector extends StatelessWidget {
  const MonthSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Tháng trước',
          icon: const Icon(Icons.chevron_left),
          onPressed: p.previousMonth,
        ),
        TextButton(
          onPressed: p.goToCurrentMonth,
          child: Text(
            Fmt.month(p.month),
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        IconButton(
          tooltip: 'Tháng sau',
          icon: const Icon(Icons.chevron_right),
          onPressed: p.isCurrentMonth ? null : p.nextMonth,
        ),
      ],
    );
  }
}

/// Một dòng giao dịch trong danh sách.
class TransactionTile extends StatelessWidget {
  final AppTransaction tx;
  final VoidCallback? onTap;

  const TransactionTile({super.key, required this.tx, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = tx.category;
    final subtitle = tx.note.isEmpty ? c.name : '${c.name} • ${tx.note}';
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: c.color.withAlpha(40),
        child: Icon(c.icon, color: c.color),
      ),
      title: Text(tx.displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        '${tx.isIncome ? '+' : '-'}${Fmt.money(tx.amount)}',
        style: TextStyle(
          color: tx.isIncome ? incomeColor : expenseColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Trạng thái rỗng.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const EmptyState({super.key, required this.message, this.icon = Icons.inbox});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outline;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: color),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}

/// Hộp thoại xác nhận, trả về true nếu người dùng đồng ý.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Xóa',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Hủy'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(ctx).colorScheme.error,
            foregroundColor: Theme.of(ctx).colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmText),
        ),
      ],
    ),
  );
  return result ?? false;
}
