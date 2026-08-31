import 'package:go_router/go_router.dart';
import '../screens/pin_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/productos/productos_screen.dart';
import '../screens/productos/producto_form_screen.dart';
import '../screens/clientes/clientes_screen.dart';
import '../screens/clientes/cliente_form_screen.dart';
import '../screens/clientes/cliente_detalle_screen.dart';
import '../screens/ventas/nueva_venta_screen.dart';
import '../screens/creditos/creditos_screen.dart';
import '../screens/creditos/credito_detalle_screen.dart';
import '../screens/cobrar/cobrar_screen.dart';
import '../screens/reportes/reportes_screen.dart';
import '../screens/config/config_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/pin',
  routes: [
    GoRoute(
      path: '/pin',
      builder: (context, state) => const PinScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/productos',
      builder: (context, state) => const ProductosScreen(),
    ),
    GoRoute(
      path: '/productos/nuevo',
      builder: (context, state) => const ProductoFormScreen(),
    ),
    GoRoute(
      path: '/productos/editar/:id',
      builder: (context, state) => ProductoFormScreen(
        productoId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/clientes',
      builder: (context, state) => const ClientesScreen(),
    ),
    GoRoute(
      path: '/clientes/nuevo',
      builder: (context, state) => const ClienteFormScreen(),
    ),
    GoRoute(
      path: '/clientes/editar/:id',
      builder: (context, state) => ClienteFormScreen(
        clienteId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/clientes/detalle/:id',
      builder: (context, state) => ClienteDetalleScreen(
        clienteId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/ventas/nueva',
      builder: (context, state) => const NuevaVentaScreen(),
    ),
    GoRoute(
      path: '/creditos',
      builder: (context, state) => const CreditosScreen(),
    ),
    GoRoute(
      path: '/creditos/detalle/:id',
      builder: (context, state) => CreditoDetalleScreen(
        clienteId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/cobrar',
      builder: (context, state) => CobrarScreen(
        clienteId: state.uri.queryParameters['clienteId'],
      ),
    ),
    GoRoute(
      path: '/reportes',
      builder: (context, state) => const ReportesScreen(),
    ),
    GoRoute(
      path: '/config',
      builder: (context, state) => const ConfigScreen(),
    ),
  ],
);
