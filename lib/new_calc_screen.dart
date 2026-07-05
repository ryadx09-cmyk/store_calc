import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'database.dart';
import 'translations.dart';

class NewCalcScreen extends StatefulWidget {
  final String lang;
  const NewCalcScreen({super.key, required this.lang});

  @override
  State<NewCalcScreen> createState() => _NewCalcScreenState();
}

class _NewCalcScreenState extends State<NewCalcScreen> {
  final _clientName = TextEditingController();
  final _clientPhone = TextEditingController();
  final _width = TextEditingController();
  final _height = TextEditingController();
  final _workerDays = TextEditingController();
  final _dailyRate = TextEditingController();
  final _transport = TextEditingController();
  final _other = TextEditingController();

  List<Map<String, dynamic>> _rideaux = [];
  List<Map<String, dynamic>> _motors = [];
  List<Map<String, dynamic>> _accessories = [];

  int? _selectedRideauId;
  int? _selectedMotorId;
  double _rideauPrice = 0;
  double _motorPrice = 0;
  double _surface = 0;
  double _workerTotal = 0;
  double _accessoriesTotal = 0;
  double _total = 0;

  final List<Map<String, dynamic>> _selectedAccessories = [];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final rideaux = await AppDatabase.getProductsByCategory('rideau');
    final motors = await AppDatabase.getProductsByCategory('moteur');
    final accessories = await AppDatabase.getProductsByCategory('accessoire');
    setState(() {
      _rideaux = rideaux;
      _motors = motors;
      _accessories = accessories;
    });
  }

  void _calculate() {
    double w = double.tryParse(_width.text) ?? 0;
    double h = double.tryParse(_height.text) ?? 0;
    _surface = w * h;

    double rideauTotal = _surface * _rideauPrice;
    _workerTotal = (int.tryParse(_workerDays.text) ?? 0) * (double.tryParse(_dailyRate.text) ?? 0);
    double transport = double.tryParse(_transport.text) ?? 0;
    double other = double.tryParse(_other.text) ?? 0;

    _total = rideauTotal + _motorPrice + _accessoriesTotal + _workerTotal + transport + other;

    setState(() {});
  }

  Future<void> _save() async {
    _calculate();
    final t = Translations.of(widget.lang);

    await AppDatabase.addOperation({
      'client_name': _clientName.text,
      'client_phone': _clientPhone.text,
      'width': double.tryParse(_width.text) ?? 0,
      'height': double.tryParse(_height.text) ?? 0,
      'surface': _surface,
      'rideau_id': _selectedRideauId,
      'motor_id': _selectedMotorId,
      'accessories': _selectedAccessories.toString(),
      'worker_days': int.tryParse(_workerDays.text) ?? 0,
      'daily_rate': double.tryParse(_dailyRate.text) ?? 0,
      'worker_total': _workerTotal,
      'transport': double.tryParse(_transport.text) ?? 0,
      'other_expenses': double.tryParse(_other.text) ?? 0,
      'total_price': _total,
      'created_at': DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${t['save']} ✓')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(widget.lang);

    return Scaffold(
      appBar: AppBar(title: Text(t['new_calc']!)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _clientName, decoration: InputDecoration(labelText: t['client_name'], border: const OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _clientPhone, decoration: InputDecoration(labelText: t['client_phone'], border: const OutlineInputBorder()), keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextField(controller: _width, decoration: InputDecoration(labelText: t['width'], border: const OutlineInputBorder()), keyboardType: TextInputType.number, onChanged: (_) => _calculate())),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: _height, decoration: InputDecoration(labelText: t['height'], border: const OutlineInputBorder()), keyboardType: TextInputType.number, onChanged: (_) => _calculate())),
              ],
            ),
            if (_surface > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('${t['surface']}: ${_surface.toStringAsFixed(2)} m²', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              decoration: InputDecoration(labelText: t['rideau_type'], border: const OutlineInputBorder()),
              items: _rideaux.map((p) => DropdownMenuItem<int>(value: p['id'] as int, child: Text('${p['name_ar']} - ${p['price']} DA'))).toList(),
              onChanged: (v) {
                _selectedRideauId = v;
                _rideauPrice = (_rideaux.firstWhere((p) => p['id'] == v)['price'] as num?)?.toDouble() ?? 0;
                _calculate();
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              decoration: InputDecoration(labelText: t['motor'], border: const OutlineInputBorder()),
              items: <Map<String, dynamic>>[
                {'id': 0, 'name_ar': 'بدون', 'price': 0},
                ..._motors,
              ].map((p) => DropdownMenuItem<int>(value: p['id'] as int, child: Text('${p['name_ar']} - ${p['price']} DA'))).toList(),
              onChanged: (v) {
                if (v == 0) {
                  _selectedMotorId = null;
                  _motorPrice = 0;
                } else {
                  _selectedMotorId = v;
                  _motorPrice = (_motors.firstWhere((p) => p['id'] == v)['price'] as num?)?.toDouble() ?? 0;
                }
                _calculate();
              },
            ),
            const SizedBox(height: 16),
            Text(t['accessories']!, style: const TextStyle(fontWeight: FontWeight.bold)),
            ..._accessories.map((acc) => CheckboxListTile(
                  title: Text('${acc['name_ar']} - ${acc['price']} DA'),
                  value: _selectedAccessories.any((a) => a['id'] == acc['id']),
                  onChanged: (checked) {
                    setState(() {
                      if (checked == true) {
                        _selectedAccessories.add(acc);
                        _accessoriesTotal += (acc['price'] as num?)?.toDouble() ?? 0;
                      } else {
                        _selectedAccessories.removeWhere((a) => a['id'] == acc['id']);
                        _accessoriesTotal -= (acc['price'] as num?)?.toDouble() ?? 0;
                      }
                      _calculate();
                    });
                  },
                )),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: TextField(controller: _workerDays, decoration: InputDecoration(labelText: t['worker_days'], border: const OutlineInputBorder()), keyboardType: TextInputType.number, onChanged: (_) => _calculate())),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: _dailyRate, decoration: InputDecoration(labelText: t['daily_rate'], border: const OutlineInputBorder()), keyboardType: TextInputType.number, onChanged: (_) => _calculate())),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextField(controller: _transport, decoration: InputDecoration(labelText: t['transport'], border: const OutlineInputBorder()), keyboardType: TextInputType.number, onChanged: (_) => _calculate())),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: _other, decoration: InputDecoration(labelText: t['other'], border: const OutlineInputBorder()), keyboardType: TextInputType.number, onChanged: (_) => _calculate())),
              ],
            ),
            const SizedBox(height: 24),
            Text('${t['total']}: ${_total.toStringAsFixed(2)} DA', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: Text(t['save']!),
            ),
          ],
        ),
      ),
    );
  }
}
