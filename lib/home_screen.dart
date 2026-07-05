import 'package:flutter/material.dart';
import 'translations.dart';
import 'new_calc_screen.dart';
import 'products_screen.dart';
import 'operations_screen.dart';
import 'expenses_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _lang = 'ar';

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(_lang);

    return Scaffold(
      appBar: AppBar(
        title: Text(t['app_name']!),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: (v) => setState(() => _lang = v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'ar', child: Text('العربية')),
              const PopupMenuItem(value: 'fr', child: Text('Français')),
              const PopupMenuItem(value: 'en', child: Text('English')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          _buildCard(
            icon: Icons.calculate,
            label: t['new_calc']!,
            color: Colors.blue,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewCalcScreen(lang: _lang))),
          ),
          _buildCard(
            icon: Icons.inventory,
            label: t['products']!,
            color: Colors.green,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductsScreen(lang: _lang))),
          ),
          _buildCard(
            icon: Icons.list_alt,
            label: t['operations']!,
            color: Colors.orange,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OperationsScreen(lang: _lang))),
          ),
          _buildCard(
            icon: Icons.money,
            label: t['expenses']!,
            color: Colors.red,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ExpensesScreen(lang: _lang))),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 12),
            Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
