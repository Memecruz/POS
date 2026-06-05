import 'package:flutter/material.dart';
import '../../core/services/session_service.dart';
import '../../core/api/api_client.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String _userName = '';
  int _totalCustomers = 0;
  int _totalProducts = 0;
  int _totalRoutes = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final session = await SessionService.get();
    setState(() => _userName = session?['name'] ?? '');

    try {
      final dio = await ApiClient.createDio();

      final customers = await dio.get('/admin/customers');
      final products  = await dio.get('/admin/products');
      final routes    = await dio.get('/admin/routes');

      setState(() {
        _totalCustomers = (customers.data as List).length;
        _totalProducts  = (products.data as List).length;
        _totalRoutes    = (routes.data as List).length;
        _loading        = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await SessionService.clear();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome
                    Text(
                      'Welcome, $_userName!',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Today: ${DateTime.now().toString().substring(0, 10)}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 24),

                    // Summary cards
                    Row(
                      children: [
                        _summaryCard(
                          icon: Icons.people,
                          label: 'Customers',
                          value: '$_totalCustomers',
                          color: const Color(0xFF1A237E),
                        ),
                        const SizedBox(width: 12),
                        _summaryCard(
                          icon: Icons.inventory,
                          label: 'Products',
                          value: '$_totalProducts',
                          color: const Color(0xFF43A047),
                        ),
                        const SizedBox(width: 12),
                        _summaryCard(
                          icon: Icons.route,
                          label: 'Routes',
                          value: '$_totalRoutes',
                          color: const Color(0xFFFB8C00),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Menu
                    const Text(
                      'Manage',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _menuTile(
                      icon: Icons.people,
                      label: 'Customers',
                      subtitle: 'Add customers & set prices',
                      color: const Color(0xFF1A237E),
                      onTap: () => Navigator.pushNamed(context, '/admin/customers'),
                    ),
                    _menuTile(
                      icon: Icons.inventory,
                      label: 'Products',
                      subtitle: 'Manage meat products',
                      color: const Color(0xFF43A047),
                      onTap: () => Navigator.pushNamed(context, '/admin/products'),
                    ),
                    _menuTile(
                      icon: Icons.route,
                      label: 'Daily Routes',
                      subtitle: 'Create & assign delivery routes',
                      color: const Color(0xFFFB8C00),
                      onTap: () => Navigator.pushNamed(context, '/admin/routes'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}