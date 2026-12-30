import 'package:flutter/material.dart';
import 'screens/auth/check_auth_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/registro_screen.dart';
import 'screens/cliente/catalogo_screen.dart';
import 'screens/cliente/carrito_screen.dart';
import 'screens/cliente/checkout_screen.dart';
import 'screens/cliente/historial_screen.dart';
import 'screens/admin/admin_productos_screen.dart';
import 'screens/admin/admin_ordenes_screen.dart';
import 'screens/admin/producto_form_screen.dart';
import 'screens/cliente/mis_pedidos_screen.dart';
import 'screens/cliente/nosotros_screen.dart';

void main() => runApp(const TecnoStoreApp());

class TecnoStoreApp extends StatelessWidget {
  const TecnoStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TecnoStore',
      debugShowCheckedModeBanner: false,
      
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light, 
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3483FA), 
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFEBEBEB), 
      ),

      initialRoute: '/check-auth',
      
      routes: {
        '/check-auth': (context) => const CheckAuthScreen(), 
        '/login': (context) => const LoginScreen(),
        '/mis-pedidos': (context) => const MisPedidosScreen(),
        '/registro': (context) => const RegistroScreen(),
        '/catalogo': (context) => const CatalogoScreen(),
        '/carrito': (context) => const CarritoScreen(),    
        '/checkout': (context) => const CheckoutScreen(subtotalProductos: 0.0),  
        '/historial': (context) => HistorialScreen(),
        '/nosotros': (context) => const NosotrosScreen(),
        '/admin/productos': (context) => const AdminProductosScreen(),
        '/admin/ordenes': (context) => const AdminOrdenesScreen(),
        '/admin/producto-form': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          return ProductoFormScreen(producto: args);
        },
      },
    );
  }
}
