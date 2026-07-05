import 'package:flutter/material.dart';
import 'database.dart';
import 'translations.dart';

class ProductsScreen extends StatefulWidget {
  final String lang;
  const ProductsScreen({super.key, required this.lang});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Map<String, dynamic>> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await AppDatabase.getProducts();
    setState(() {
      _products = data;
      _loading = false;
    });
  }

  Future<void> _delete(int id) async {
    await AppDatabase.deleteProduct(id);
    _load();
  }

  Future<void> _showAddDialog() async {
    final t = Translations.of(widget.lang);
    final nameAr = TextEditingController();
    final nameFr = TextEditingController();
    final nameEn = TextEditingController();
    final price = TextEditingController();
    String category = 'rideau';
    String unit = 'm2';

    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          title: Text(t['add_product']!),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameAr, decoration: const InputDecoration(labelText: 'الاسم (عربي)', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(controller: nameFr, decoration: const InputDecoration(labelText: 'Nom (FR)', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(controller: nameEn, decoration: const InputDecoration(labelText: 'Name (EN)', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(controller: price, decoration: InputDecoration(labelText: t['price'], border: const OutlineInputBorder()), keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: InputDecoration(labelText: t['category'], border: const OutlineInputBorder()),
                  items: [
                    DropdownMenuItem(value: 'rideau', child: Text(t['rideau']!)),
                    DropdownMenuItem(value: 'moteur', child: Text(t['moteur']!)),
                    DropdownMenuItem(value: 'accessoire', child: Text(t['accessoire']!)),
                  ],
                  onChanged: (v) => setDState(() => category = v!),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: unit,
                  decoration: InputDecoration(labelText: t['unit'], border: const OutlineInputBorder()),
                  items: [
                    DropdownMenuItem(value: 'm2', child: Text(t['m2']!)),
                    DropdownMenuItem(value: 'piece', child: Text(t['piece']!)),
                  ],
                  onChanged: (v) => setDState(() => unit = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t['cancel']!)),
            ElevatedButton(
              onPressed: () async {
                if (nameAr.text.isNotEmpty && price.text.isNotEmpty) {
                  await AppDatabase.addProduct({
                    'name_ar': nameAr.text,
                    'name_fr': nameFr.text,
                    'name_en': nameEn.text,
                    'category': category,
                    'unit': unit,
                    'price': double.tryParse(price.text) ?? 0,
                  });
                  if (ctx.mounted) Navigator.pop(ctx);
                  _load();
                }
              },
              child: Text(t['add']!),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(widget.lang);

    return Scaffold(
      appBar: AppBar(title: Text(t['products']!)),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
              ? Center(child: Text(t['no_data']!))
              : ListView.builder(
                  itemCount: _products.length,
                  itemBuilder: (ctx, i) {
                    final p = _products[i];
                    return ListTile(
                      title: Text('${p['name_ar']} - ${p['price']} DA'),
                      subtitle: Text('${p['category']} | ${p['unit']}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _delete(p['id'] as int),
                      ),
                    );
                  },
                ),
    );
  }
}
