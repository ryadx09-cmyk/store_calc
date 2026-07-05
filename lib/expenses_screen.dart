import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'database.dart';
import 'translations.dart';

class ExpensesScreen extends StatefulWidget {
  final String lang;
  const ExpensesScreen({super.key, required this.lang});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  List<Map<String, dynamic>> _expenses = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await AppDatabase.getExpenses();
    setState(() {
      _expenses = data;
      _loading = false;
    });
  }

  Future<void> _showAddDialog() async {
    final t = Translations.of(widget.lang);
    final name = TextEditingController();
    final days = TextEditingController();
    final rate = TextEditingController();

    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t['expenses']!),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: InputDecoration(labelText: t['client_name'], border: const OutlineInputBorder())),
            const SizedBox(height: 8),
            TextField(controller: days, decoration: InputDecoration(labelText: t['worker_days'], border: const OutlineInputBorder()), keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(controller: rate, decoration: InputDecoration(labelText: t['daily_rate'], border: const OutlineInputBorder()), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t['cancel']!)),
          ElevatedButton(
            onPressed: () async {
              if (name.text.isNotEmpty && days.text.isNotEmpty && rate.text.isNotEmpty) {
                int d = int.tryParse(days.text) ?? 0;
                double r = double.tryParse(rate.text) ?? 0;
                await AppDatabase.addExpense({
                  'worker_name': name.text,
                  'days': d,
                  'daily_rate': r,
                  'total': d * r,
                  'date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
                });
                if (ctx.mounted) Navigator.pop(ctx);
                _load();
              }
            },
            child: Text(t['save']!),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(widget.lang);

    double totalExpenses = _expenses.fold(0, (sum, e) => sum + ((e['total'] as num?)?.toDouble() ?? 0));

    return Scaffold(
      appBar: AppBar(title: Text(t['expenses']!)),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _expenses.isEmpty
              ? Center(child: Text(t['no_data']!))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('${t['total']}: $totalExpenses DA',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _expenses.length,
                        itemBuilder: (ctx, i) {
                          final e = _expenses[i];
                          return ListTile(
                            title: Text(e['worker_name'] as String),
                            subtitle: Text('${e['date']} | ${e['days']} ${t['worker_days']} × ${e['daily_rate']} DA'),
                            trailing: Text('${e['total']} DA', style: const TextStyle(fontWeight: FontWeight.bold)),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}
