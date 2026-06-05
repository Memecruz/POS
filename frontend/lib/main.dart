import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/connectivity_service.dart';
import 'shared/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/admin/admin_dashboard.dart';
import 'features/admin/customers/customers_screen.dart';
import 'features/admin/customers/add_customer_screen.dart';
import 'features/pos/pos_screen.dart';
import 'features/admin/products/products_screen.dart';
import 'features/admin/routes/routes_screen.dart';
import 'features/admin/routes/add_route_screen.dart';
import 'features/pos/order/order_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FrozenMeatPosApp());
}

class FrozenMeatPosApp extends StatelessWidget {
  const FrozenMeatPosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ConnectivityService()),
      ],
      child: MaterialApp(
        title: 'Frozen Meat POS',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        initialRoute: '/',
        routes: {
          '/'                      : (context) => const LoginScreen(),
          '/admin'                 : (context) => const AdminDashboard(),
          '/pos'                   : (context) => const PosScreen(),
          '/admin/customers'       : (context) => const CustomersScreen(),
          '/admin/customers/add'   : (context) => const AddCustomerScreen(),
          '/admin/products'        : (context) => const ProductsScreen(),
          '/admin/routes'          : (context) => const RoutesScreen(),
          '/admin/routes/add'      : (context) => const AddRouteScreen(),
          '/admin/customers/detail': (context) => const Scaffold(body: Center(child: Text('Customer Detail - Coming Soon'))),
          '/pos/order'  : (context) => const OrderScreen(),
          '/pos/payment': (context) => const Scaffold(
                    body: Center(child: Text('Payment - Coming Soon'))),
        },
      ),
    );
  }
}