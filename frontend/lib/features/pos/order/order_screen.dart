import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  Map? _order;
  List _prices = [];
  List _items = [];
  bool _loading = true;
  String? _error;

  late int _orderId;
  late String _customerName;
  late double _customerBalance;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)!.settings.arguments as Map;
    _orderId         = args['order_id'];
    _customerName    = args['customer_name'];
    _customerBalance = args['customer_balance'];
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    try {
      final dio = await ApiClient.createDio();
      final response = await dio.get('/pos/orders/$_orderId');
      setState(() {
        _order  = response.data;
        _prices = response.data['prices'];
        _items  = response.data['items'];
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  double get _orderTotal {
    return _items.fold(0.0, (sum, item) =>
        sum + double.parse(item['subtotal'].toString()));
  }

  void _showAddItemDialog(Map product) {
    final List<TextEditingController> weightControllers = [
      TextEditingController()
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(product['product_name']),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '₱${product['price_per_kg']}/kg',
                  style: const TextStyle(
                    color: Color(0xFF1A237E),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Enter weight per piece (kg):',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),

                ...weightControllers.asMap().entries.map((entry) =>
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: entry.value,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: InputDecoration(
                                hintText: '0.0',
                                suffixText: 'kg',
                                labelText: 'Piece ${entry.key + 1}',
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                              ),
                            ),
                          ),
                          if (weightControllers.length > 1)
                            IconButton(
                              icon: const Icon(Icons.remove_circle,
                                  color: Colors.red),
                              onPressed: () => setDialogState(() =>
                                  weightControllers.removeAt(entry.key)),
                            ),
                        ],
                      ),
                    )),

                // Add piece button
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add piece'),
                  onPressed: () => setDialogState(() =>
                      weightControllers.add(TextEditingController())),
                ),

                // Live subtotal
                const Divider(),
                Builder(builder: (context) {
                  double total = 0;
                  for (final c in weightControllers) {
                    total += double.tryParse(c.text) ?? 0;
                  }
                  final subtotal =
                      total * double.parse(product['price_per_kg'].toString());
                  return Text(
                    'Subtotal: ₱${subtotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF1A237E),
                    ),
                  );
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final weights = weightControllers
                    .map((c) => double.tryParse(c.text.trim()) ?? 0.0)
                    .where((w) => w > 0)
                    .toList();

                if (weights.isEmpty) return;

                try {
                  final dio = await ApiClient.createDio();
                  await dio.post('/pos/orders/$_orderId/items', data: {
                    'product_id': product['product_id'],
                    'weights'   : weights,
                  });
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  _loadOrder();
                } catch (e) {
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_customerName),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Balance banner
                if (_customerBalance > 0)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    color: Colors.red.shade50,
                    child: Row(
                      children: [
                        const Icon(Icons.warning,
                            color: Colors.red, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'Previous balance: ₱${_customerBalance.toStringAsFixed(2)}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Products grid
                        const Text('Products',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                        const SizedBox(height: 12),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.5,
                          ),
                          itemCount: _prices.length,
                          itemBuilder: (context, index) {
                            final p = _prices[index];
                            return GestureDetector(
                              onTap: () => _showAddItemDialog(p),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A237E),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      p['product_name'],
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      '₱${p['price_per_kg']}/kg',
                                      style: const TextStyle(
                                          color: Colors.white70),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 24),

                        // Order items
                        if (_items.isNotEmpty) ...[
                          const Text('Order Items',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                          const SizedBox(height: 12),
                          ..._items.map((item) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: Colors.grey.shade200),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          item['product_name'],
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          '₱${double.parse(item['subtotal'].toString()).toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1A237E),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '₱${item['price_per_kg']}/kg × ${item['total_weight']}kg',
                                      style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12),
                                    ),
                                    Text(
                                      'Pieces: ${(item['weights'] as List).map((w) => '${w}kg').join(', ')}',
                                      style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      ],
                    ),
                  ),
                ),

                // Order total + checkout
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade300,
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Order Total',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                          Text(
                            '₱${_orderTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A237E),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.payment),
                          label: const Text('Collect Payment',
                              style: TextStyle(fontSize: 16)),
                          onPressed: _items.isEmpty
                              ? null
                              : () async {
                                  await Navigator.pushNamed(
                                    context,
                                    '/pos/payment',
                                    arguments: {
                                      'order_id'        : _orderId,
                                      'customer_name'   : _customerName,
                                      'customer_balance': _customerBalance,
                                      'order_total'     : _orderTotal,
                                    },
                                  );
                                  _loadOrder();
                                },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}