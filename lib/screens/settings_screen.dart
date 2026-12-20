import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';

/// Hộp thoại đặt ngân sách hàng tháng.
Future<void> showBudgetDialog(BuildContext context) async {
  final p = context.read<TransactionProvider>();
  final ctrl = TextEditingController(
    text: p.monthlyBudget > 0 ? Fmt.groupDigits(p.monthlyBudget.round()) : '',
  );
  final result = await showDialog<double>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Ngân sách hàng tháng'),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [ThousandsFormatter()],
        decoration: const InputDecoration(
          hintText: 'Ví dụ: 5.000.000',
          suffixText: '₫',
          helperText: 'Để trống hoặc nhập 0 để tắt ngân sách',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, Fmt.parseAmount(ctrl.text)),
          child: const Text('Lưu'),
        ),
      ],
    ),
  );
  if (result != null) await p.setBudget(result);
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    final error = Theme.of(context).colorScheme.error;

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        children: [
          const _SectionTitle('Ngân sách'),
          ListTile(
            leading: const Icon(Icons.savings_outlined),
            title: const Text('Ngân sách hàng tháng'),
            subtitle: Text(p.monthlyBudget > 0
                ? Fmt.money(p.monthlyBudget)
                : 'Chưa đặt'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showBudgetDialog(context),
          ),
          const Divider(),
          const _SectionTitle('Tổng quan'),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Tổng số giao dịch'),
            trailing: Text('${p.allTransactions.length}'),
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('Tổng số dư'),
            trailing: Text(
              Fmt.money(p.totalBalance),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: p.totalBalance >= 0 ? incomeColor : expenseColor,
              ),
            ),
          ),
          const Divider(),
          const _SectionTitle('Dữ liệu'),
          ListTile(
            leading: const Icon(Icons.auto_awesome_outlined),
            title: const Text('Thêm dữ liệu mẫu'),
            subtitle: const Text('Tạo giao dịch mẫu cho tháng này và tháng trước'),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              await p.addSampleData();
              messenger.showSnackBar(
                const SnackBar(content: Text('Đã thêm dữ liệu mẫu')),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined, color: error),
            title: Text('Xóa toàn bộ dữ liệu', style: TextStyle(color: error)),
            subtitle: const Text('Không thể hoàn tác'),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              final ok = await showConfirmDialog(
                context,
                title: 'Xóa toàn bộ dữ liệu?',
                message: 'Tất cả giao dịch sẽ bị xóa vĩnh viễn.',
                confirmText: 'Xóa hết',
              );
              if (!ok) return;
              await p.deleteAll();
              messenger.showSnackBar(
                const SnackBar(content: Text('Đã xóa toàn bộ dữ liệu')),
              );
            },
          ),
          const Divider(),
          const AboutListTile(
            icon: Icon(Icons.info_outline),
            applicationName: 'Quản lý chi tiêu',
            applicationVersion: '1.0.0',
            applicationLegalese: 'Bài tập lớn môn Lập trình Android',
            child: Text('Giới thiệu ứng dụng'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
