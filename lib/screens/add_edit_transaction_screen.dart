import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_transaction.dart';
import '../models/category.dart';
import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';

/// Mở màn hình thêm (tx == null) hoặc sửa giao dịch.
Future<void> openTransactionForm(BuildContext context, {AppTransaction? tx}) {
  return Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => AddEditTransactionScreen(transaction: tx)),
  );
}

class AddEditTransactionScreen extends StatefulWidget {
  final AppTransaction? transaction;

  const AddEditTransactionScreen({super.key, this.transaction});

  @override
  State<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _noteCtrl;
  late TxType _type;
  late String _categoryId;
  late DateTime _date;
  bool _saving = false;

  bool get _isEdit => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final t = widget.transaction;
    _type = t?.type ?? TxType.expense;
    _amountCtrl = TextEditingController(
        text: t == null ? '' : Fmt.groupDigits(t.amount.round()));
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _noteCtrl = TextEditingController(text: t?.note ?? '');
    _categoryId = t?.categoryId ?? Categories.byType(_type).first.id;
    _date = t?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _changeType(TxType type) {
    setState(() {
      _type = type;
      if (Categories.byId(_categoryId).type != type) {
        _categoryId = Categories.byType(type).first.id;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _date = DateTime(
            picked.year, picked.month, picked.day, _date.hour, _date.minute);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final tx = AppTransaction(
      id: widget.transaction?.id,
      title: _titleCtrl.text.trim(),
      amount: Fmt.parseAmount(_amountCtrl.text),
      type: _type,
      categoryId: _categoryId,
      date: _date,
      note: _noteCtrl.text.trim(),
    );

    final p = context.read<TransactionProvider>();
    if (_isEdit) {
      await p.update(tx);
    } else {
      await p.add(tx);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Xóa giao dịch?',
      message: 'Giao dịch này sẽ bị xóa vĩnh viễn.',
    );
    if (!ok || !mounted) return;
    await context.read<TransactionProvider>().delete(widget.transaction!.id!);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _type == TxType.expense ? expenseColor : incomeColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Sửa giao dịch' : 'Thêm giao dịch'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Xóa',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<TxType>(
              segments: const [
                ButtonSegment(
                  value: TxType.expense,
                  label: Text('Chi tiêu'),
                  icon: Icon(Icons.north_east),
                ),
                ButtonSegment(
                  value: TxType.income,
                  label: Text('Thu nhập'),
                  icon: Icon(Icons.south_west),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => _changeType(s.first),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _amountCtrl,
              autofocus: !_isEdit,
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsFormatter()],
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: typeColor,
              ),
              decoration: const InputDecoration(
                labelText: 'Số tiền',
                suffixText: '₫',
                prefixIcon: Icon(Icons.payments_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (v) => Fmt.parseAmount(v ?? '') <= 0
                  ? 'Vui lòng nhập số tiền lớn hơn 0'
                  : null,
            ),
            const SizedBox(height: 20),
            Text('Danh mục', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in Categories.byType(_type))
                  ChoiceChip(
                    avatar: Icon(
                      c.icon,
                      size: 18,
                      color: c.id == _categoryId ? Colors.white : c.color,
                    ),
                    label: Text(c.name),
                    selected: c.id == _categoryId,
                    showCheckmark: false,
                    selectedColor: c.color,
                    labelStyle: TextStyle(
                      color: c.id == _categoryId ? Colors.white : null,
                    ),
                    onSelected: (_) => setState(() => _categoryId = c.id),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _titleCtrl,
              maxLength: 50,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Tiêu đề (không bắt buộc)',
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(4),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Ngày',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                  border: OutlineInputBorder(),
                ),
                child: Text(Fmt.date(_date)),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _noteCtrl,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Ghi chú',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.notes),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.check),
              label: Text(_isEdit ? 'Cập nhật' : 'Lưu giao dịch'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
