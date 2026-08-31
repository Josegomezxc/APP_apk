import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nacho_pos/services/seed_service.dart';

void main() async {
  print('Iniciando carga de 1 mes de datos de prueba en Supabase...');
  await Supabase.initialize(
    url: 'https://ptxbrxlkdkpfcivxtujf.supabase.co',
    publishableKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InB0eGJyeGxrZGtwZmNpdnh0dWpmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODgxOTkyMTYsImV4cCI6MjEwMzc3NTIxNn0.nn3WvsQyOgKrTcXhePazQd3kQ9o78FpZMfqJrbAjuzk',
  );

  final seeder = SeedService();
  await seeder.sembrarDatosDePrueba();
  print('¡EXITO TOTAL! Se ha generado 1 mes completo de datos de prueba.');
}
