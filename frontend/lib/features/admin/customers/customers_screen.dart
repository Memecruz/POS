import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  List _customers = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    try {
      final dio = await ApiClient.createDio();
      final response = await dio.get('/admin/customers');
      setState(() {
        _customers = response.data;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1A237E),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          await Navigator.pushNamed(context, '/admin/customers/add');
          _loadCustomers();
        },
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadCustomers,
              child: _customers.isEmpty
                  ? const Center(child: Text('No customers yet. Add one!'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _customers.length,
                      itemBuilder: (context, index) {
                        final c = _customers[index];
                        final balance = double.parse(
                            c['balance'].toString());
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
                            leading: CircleAvatar(
                              backgroundColor:
                                  const Color(0xFF1A237E).withOpacity(0.1),
                              child: Text(
                                c['name'][0].toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFF1A237E),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              c['name'],
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              balance > 0
                                  ? 'Balance: ₱${balance.toStringAsFixed(2)}'
                                  : 'No balance',
                              style: TextStyle(
                                color: balance > 0
                                    ? Colors.red
                                    : Colors.green,
                              ),
                            ),
                            trailing: const Icon(
                                Icons.arrow_forward_ios, size: 16),
                            onTap: () async {
                              await Navigator.pushNamed(
                                context,
                                '/admin/customers/detail',
                                arguments: c,
                              );
                              _loadCustomers();
                            },
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}