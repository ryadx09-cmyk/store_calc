import 'package:flutter/material.dart';
import 'database.dart';
import 'translations.dart';

class OperationsScreen extends StatefulWidget {
  final String lang;
  const OperationsScreen({super.key, required this.lang});

  @override
  State<OperationsScreen> createState() => _OperationsScreenState();
}

class _OperationsScreenState extends State<OperationsScreen> {
  List<Map<String, dynamic>> _operations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await AppDatabase.getOperations();
    setState(() {
      _operations = data;
      _loading = false;
    });
  }

  Future<void> _changeStatus(int id, String status) async {
    await AppDatabase.updateOperationStatus(id, status);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(widget.lang);

    return Scaffold(
      appBar: AppBar(title: Text(t['operations']!)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _operations.isEmpty
              ? Center(child: Text(t['no_data']!))
              : ListView.builder(
                  itemCount: _operations.length,
                  itemBuilder: (ctx, i) {
                    final op = _operations[i];
                    String statusText = op['status'] == 'pending'
                        ? t['pending']!
                        : op['status'] == 'done'
                            ? t['done']!
                            : t['delivered']!;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ExpansionTile(
                        title: Text('${op['client_name']} - ${op['total_price']} DA'),
                        subtitle: Text('${op['created_at']} | $statusText'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${t['surface']}: ${op['surface']} m²'),
                                Text('${t['worker_days']}: ${op['worker_days']} × ${op['daily_rate']} = ${op['worker_total']} DA'),
                                Text('${t['transport']}: ${op['transport']} DA'),
                                Text('${t['other']}: ${op['other_expenses']} DA'),
                                Text('${t['total']}: ${op['total_price']} DA', style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    _statusButton(op['id'] as int, 'pending', t['pending']!, op['status'] as String),
                                    _statusButton(op['id'] as int, 'done', t['done']!, op['status'] as String),
                                    _statusButton(op['id'] as int, 'delivered', t['delivered']!, op['status'] as String),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  Widget _statusButton(int id, String status, String label, String current) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: current == status,
        onSelected: (_) => _changeStatus(id, status),
      ),
    );
  }
}
