import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api/api_client.dart';
import '../../core/services/session_service.dart';
import '../../core/services/connectivity_service.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  Map? _route;
  List _customers = [];
  bool _loading = true;
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _loadRoute();
  }

  Future<void> _loadRoute() async {
    final session = await SessionService.get();
    setState(() => _userName = session?['name'] ?? '');

    try {
      final dio = await ApiClient.createDio();
      final response = await dio.get('/pos/route/today');
      setState(() {
        _route     = response.data;
        _customers = response.data['customers'];
        _loading   = false;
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

  Color _statusColor(String status) {
    switch (status) {
      case 'delivered': return const Color(0xFF43A047);
      case 'cancelled': return Colors.red;
      default:          return const Color(0xFFFB8C00);
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'delivered': return Icons.check_circle;
      case 'cancelled': return Icons.cancel;
      default:          return Icons.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityService>().isOnline;

    return Scaffold(
      appBar: AppBar(
        title: Text(_route != null ? _route!['name'] : 'POS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          // Offline banner
          if (!isOnline)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.orange,
              child: const Row(
                children: [
                  Icon(Icons.wifi_off, color: Colors.white, size: 16),
                  SizedBox(width: 8),
                  Text('Offline Mode',
                      style: TextStyle(color: Colors.white)),
                ],
              ),
            ),

          // Route info
          if (_route != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: const Color(0xFF1A237E),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today,
                      color: Colors.white70, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    _route!['date'],
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const Spacer(),
                  const Icon(Icons.people, color: Colors.white70, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    '${_customers.length} customers',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

          // Customer list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _route == null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.route,
                                size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text(
                              'No route assigned for today.',
                              style: TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _loadRoute,
                              child: const Text('Refresh'),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadRoute,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _customers.length,
                          itemBuilder: (context, index) {
                            final c = _customers[index];
                            final order  = c['order'];
                            final status = order?['status'] ?? 'pending';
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
                                      _statusColor(status).withOpacity(0.1),
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      color: _statusColor(status),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  c['name'],
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    if (balance > 0)
                                      Text(
                                        'Balance: ₱${balance.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            color: Colors.red,
                                            fontSize: 12),
                                      ),
                                    if (order != null)
                                      Text(
                                        'Total: ₱${double.parse(order['total_amount'].toString()).toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            fontSize: 12),
                                      ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _statusIcon(status),
                                      color: _statusColor(status),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.arrow_forward_ios,
                                        size: 14),
                                  ],
                                ),
                                onTap: order != null
                                    ? () async {
                                        await Navigator.pushNamed(
                                          context,
                                          '/pos/order',
                                          arguments: {
                                            'order_id'      : order['id'],
                                            'customer_name' : c['name'],
                                            'customer_balance': balance,
                                          },
                                        );
                                        _loadRoute();
                                      }
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
          ),

          // Close shift button
          if (_route != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                  ),
                  icon: const Icon(Icons.stop_circle),
                  label: const Text('Close Shift',
                      style: TextStyle(fontSize: 16)),
                  onPressed: () => _confirmCloseShift(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _confirmCloseShift() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close Shift'),
        content: const Text(
            'Are you sure you want to close the shift? This will end the route.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              try {
                final dio = await ApiClient.createDio();
                final response = await dio.post('/pos/shift/close');
                if (!mounted) return;
                final summary = response.data['summary'];
                _showShiftSummary(summary);
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Failed to close shift.')),
                );
              }
            },
            child: const Text('Close Shift'),
          ),
        ],
      ),
    );
  }

  void _showShiftSummary(Map summary) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Shift Summary'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _summaryRow('Route',     summary['route']),
            _summaryRow('Date',      summary['date']),
            _summaryRow('Total Sales',
                '₱${double.parse(summary['total_sales'].toString()).toStringAsFixed(2)}'),
            _summaryRow('Collected',
                '₱${double.parse(summary['total_collected'].toString()).toStringAsFixed(2)}'),
            _summaryRow('Utang',
                '₱${double.parse(summary['total_utang'].toString()).toStringAsFixed(2)}'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/');
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}