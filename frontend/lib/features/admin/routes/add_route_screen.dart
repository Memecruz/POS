import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';

class AddRouteScreen extends StatefulWidget {
  const AddRouteScreen({super.key});

  @override
  State<AddRouteScreen> createState() => _AddRouteScreenState();
}

class _AddRouteScreenState extends State<AddRouteScreen> {
  final _nameController = TextEditingController();
  List _posUsers = [];
  List _customers = [];
  List<int> _selectedCustomers = [];
  int? _selectedPosUserId;
  DateTime _selectedDate = DateTime.now();
  bool _loading = false;
  bool _loadingData = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final dio = await ApiClient.createDio();
      final usersResponse     = await dio.get('/admin/users');
      final customersResponse = await dio.get('/admin/customers');
      setState(() {
        _posUsers  = (usersResponse.data as List)
            .where((u) => u['role'] == 'pos')
            .toList();
        _customers    = customersResponse.data;
        _loadingData  = false;
      });
    } catch (e) {
      setState(() => _loadingData = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() => _error = 'Route name is required.');
      return;
    }
    if (_selectedPosUserId == null) {
      setState(() => _error = 'Please select a POS account.');
      return;
    }
    if (_selectedCustomers.isEmpty) {
      setState(() => _error = 'Please add at least one customer.');
      return;
    }

    setState(() {
      _loading = true;
      _error   = null;
    });

    try {
      final dio = await ApiClient.createDio();
      await dio.post('/admin/routes', data: {
        'name'        : _nameController.text.trim(),
        'pos_user_id' : _selectedPosUserId,
        'date'        : _selectedDate.toString().substring(0, 10),
        'customers'   : _selectedCustomers,
      });

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() => _error = 'Failed to create route.');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Route')),
      body: _loadingData
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_error != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Text(_error!,
                          style: const TextStyle(color: Colors.red)),
                    ),

                  // Route name
                  const Text('Route Name',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Route 2',
                      prefixIcon: Icon(Icons.route),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Date
                  const Text('Delivery Date',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today,
                              color: Colors.grey),
                          const SizedBox(width: 12),
                          Text(_selectedDate.toString().substring(0, 10)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // POS Account
                  const Text('Assign POS Account',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _selectedPosUserId,
                    decoration: const InputDecoration(
                      hintText: 'Select POS',
                      prefixIcon: Icon(Icons.point_of_sale),
                    ),
                    items: _posUsers
                        .map((u) => DropdownMenuItem<int>(
                              value: u['id'],
                              child: Text(u['name']),
                            ))
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _selectedPosUserId = val),
                  ),
                  const SizedBox(height: 16),

                  // Customers
                  const Text('Add Customers (in delivery order)',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ..._customers.map((c) {
                    final isSelected = _selectedCustomers.contains(c['id']);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF1A237E).withOpacity(0.05)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF1A237E)
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: CheckboxListTile(
                        value: isSelected,
                        activeColor: const Color(0xFF1A237E),
                        title: Text(c['name']),
                        subtitle: Text(
                          'Balance: ₱${double.parse(c['balance'].toString()).toStringAsFixed(2)}',
                          style: TextStyle(
                            color: double.parse(c['balance'].toString()) > 0
                                ? Colors.red
                                : Colors.green,
                          ),
                        ),
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedCustomers.add(c['id']);
                            } else {
                              _selectedCustomers.remove(c['id']);
                            }
                          });
                        },
                      ),
                    );
                  }),

                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _save,
                      child: _loading
                          ? const CircularProgressIndicator(
                              color: Colors.white)
                          : const Text('Create Route',
                              style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}