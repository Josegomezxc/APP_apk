import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/productos_provider.dart';
import 'providers/clientes_provider.dart';
import 'providers/ventas_provider.dart';
import 'providers/reportes_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('es', null);

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await Supabase.initialize(
    url: 'https://ptxbrxlkdkpfcivxtujf.supabase.co',
    publishableKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InB0eGJyeGxrZGtwZmNpdnh0dWpmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODgxOTkyMTYsImV4cCI6MjEwMzc3NTIxNn0.nn3WvsQyOgKrTcXhePazQd3kQ9o78FpZMfqJrbAjuzk',
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductosProvider()),
        ChangeNotifierProvider(create: (_) => ClientesProvider()),
        ChangeNotifierProvider(create: (_) => VentasProvider()),
        ChangeNotifierProvider(create: (_) => ReportesProvider()),
      ],
      child: const NachoPosApp(),
    ),
  );
}
