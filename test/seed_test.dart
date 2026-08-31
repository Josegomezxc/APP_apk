import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nacho_pos/services/seed_service.dart';

class TestHttpOverrides extends HttpOverrides {}

void main() {
  HttpOverrides.global = TestHttpOverrides();

  test('Sembrar 1 mes de datos de prueba en Supabase', () async {
    print('Iniciando sembrado de 1 mes de datos en Supabase...');
    final client = SupabaseClient(
      'https://ptxbrxlkdkpfcivxtujf.supabase.co',
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InB0eGJyeGxrZGtwZmNpdnh0dWpmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODgxOTkyMTYsImV4cCI6MjEwMzc3NTIxNn0.nn3WvsQyOgKrTcXhePazQd3kQ9o78FpZMfqJrbAjuzk',
    );

    final seeder = SeedService(client: client);
    await seeder.sembrarDatosDePrueba();
    print('¡EXITO TOTAL! 1 mes de datos generado correctamente.');
  });
}
