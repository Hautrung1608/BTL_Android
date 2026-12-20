import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import 'add_edit_transaction_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    final recent = p.monthTransactions.take(5).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý chi tiêu')),
      body: p.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: p.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                children: [
                  const MonthSelector(),
                  _BalanceCard(balance: p.monthBalance, total: p.totalBalance),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Thu nhập',
                          amount: p.monthIncome,
                          icon: Icons.south_west,
                          color: incomeColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          label: 'Chi tiêu',
                          amount: p.monthExpense,
                          icon: Icons.north_east,
                          color: expenseColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _BudgetCard(budget: p.monthlyBudget, spent: p.monthExpense),
                  const SizedBox(height: 20),
                  Text('Giao dịch gần đây',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (recent.isEmpty)
                    const EmptyState(
                      icon: Icons.receipt_long_outlined,
                      message: 'Chưa có giao dịch nào trong tháng này.\n'
                          'Nhấn "Thêm" để ghi lại khoản thu/chi đầu tiên.',
                    )
                  else
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (final tx in recent)
                            TransactionTile(
                              tx: tx,
                              onTap: () => openTransactionForm(context, tx: tx),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final double balance;
  final double total;

  const _BalanceCard({required this.balance, required this.total});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const white70 = TextStyle(color: Colors.white70);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Số dư tháng này', style: white70),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              Fmt.money(balance),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined,
                  color: Colors.white70, size: 18),
              const SizedBox(width: 6),
              Text('Tổng số dư: ${Fmt.money(total)}', style: white70),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final double amount;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withAlpha(30),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      Fmt.money(amount),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final double budget;
  final double spent;

  const _BudgetCard({required this.budget, required this.spent});

  @override
  Widget build(BuildContext context) {
    if (budget <= 0) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.savings_outlined),
          title: const Text('Chưa đặt ngân sách tháng'),
          subtitle: const Text('Đặt hạn mức để theo dõi chi tiêu'),
          trailing: TextButton(
            onPressed: () => showBudgetDialog(context),
            child: const Text('Đặt ngay'),
          ),
        ),
      );
    }

    final ratio = spent / budget;
    final color = ratio < 0.8
        ? incomeColor
        : ratio < 1
            ? Colors.orange
            : expenseColor;
    final remaining = budget - spent;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showBudgetDialog(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.savings_outlined, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(child: Text('Ngân sách tháng')),
                  Text('${(ratio * 100).toStringAsFixed(0)}%',
                      style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: ratio.clamp(0.0, 1.0),
                  minHeight: 10,
                  color: color,
                  backgroundColor: color.withAlpha(40),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Đã chi ${Fmt.money(spent)} / ${Fmt.money(budget)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 2),
              Text(
                remaining >= 0
                    ? 'Còn lại ${Fmt.money(remaining)}'
                    : 'Đã vượt ngân sách ${Fmt.money(-remaining)}!',
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
