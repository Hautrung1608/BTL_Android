import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  TxType _type = TxType.expense;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    final totals = p.categoryTotals(_type);
    final total = totals.values.fold(0.0, (a, b) => a + b);
    final mainColor = _type == TxType.expense ? expenseColor : incomeColor;

    return Scaffold(
      appBar: AppBar(title: const Text('Thống kê')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const MonthSelector(),
          SegmentedButton<TxType>(
            segments: const [
              ButtonSegment(value: TxType.expense, label: Text('Chi tiêu')),
              ButtonSegment(value: TxType.income, label: Text('Thu nhập')),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 16),
          if (totals.isEmpty)
            const EmptyState(
              icon: Icons.pie_chart_outline,
              message: 'Không có dữ liệu trong tháng này',
            )
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('Theo danh mục',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    DonutChart(
                      values: totals.values.toList(),
                      colors: totals.keys.map((c) => c.color).toList(),
                      size: 200,
                      center: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Tổng'),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              Fmt.money(total),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: mainColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (final e in totals.entries)
                      _CategoryRow(
                        category: e.key,
                        amount: e.value,
                        percent: total == 0 ? 0 : e.value / total,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Theo ngày trong tháng',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    DailyBarChart(values: p.dailyTotals(_type), color: mainColor),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final TxCategory category;
  final double amount;
  final double percent;

  const _CategoryRow({
    required this.category,
    required this.amount,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    final c = category;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: c.color.withAlpha(40),
            child: Icon(c.icon, color: c.color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text(c.name)),
                    Text(Fmt.money(amount),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 6,
                    color: c.color,
                    backgroundColor: c.color.withAlpha(30),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 52,
            child: Text(
              '${(percent * 100).toStringAsFixed(1)}%',
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
