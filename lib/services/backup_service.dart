import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';

class BackupService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Genera un JSON completo con la copia de seguridad de toda la tienda
  Future<String> exportarBackupJson() async {
    final productos = await _client.from('productos').select();
    final clientes = await _client.from('clientes').select();
    final ventas = await _client.from('ventas').select();
    final ventaDetalles = await _client.from('venta_detalles').select();
    final pagos = await _client.from('pagos').select();

    final backupData = {
      'versión': '1.0.0',
      'fecha_exportación': DateTime.now().toIso8601String(),
      'productos': productos,
      'clientes': clientes,
      'ventas': ventas,
      'venta_detalles': ventaDetalles,
      'pagos': pagos,
    };

    return const JsonEncoder.withIndent('  ').convert(backupData);
  }

  /// Restaura los datos desde un string JSON de backup
  Future<void> restaurarBackupJson(String jsonString) async {
    final Map<String, dynamic> data = jsonDecode(jsonString);

    // 1. Limpiar tablas existentes
    try {
      await _client.from('venta_detalles').delete().neq('id', '00000000-0000-0000-0000-000000000000');
      await _client.from('pagos').delete().neq('id', '00000000-0000-0000-0000-000000000000');
      await _client.from('ventas').delete().neq('id', '00000000-0000-0000-0000-000000000000');
      await _client.from('clientes').delete().neq('id', '00000000-0000-0000-0000-000000000000');
      await _client.from('productos').delete().neq('id', '00000000-0000-0000-0000-000000000000');
    } catch (_) {}

    // 2. Insertar productos
    if (data['productos'] != null && (data['productos'] as List).isNotEmpty) {
      await _client.from('productos').insert(List<Map<String, dynamic>>.from(data['productos']));
    }

    // 3. Insertar clientes
    if (data['clientes'] != null && (data['clientes'] as List).isNotEmpty) {
      await _client.from('clientes').insert(List<Map<String, dynamic>>.from(data['clientes']));
    }

    // 4. Insertar ventas
    if (data['ventas'] != null && (data['ventas'] as List).isNotEmpty) {
      await _client.from('ventas').insert(List<Map<String, dynamic>>.from(data['ventas']));
    }

    // 5. Insertar venta_detalles
    if (data['venta_detalles'] != null && (data['venta_detalles'] as List).isNotEmpty) {
      await _client.from('venta_detalles').insert(List<Map<String, dynamic>>.from(data['venta_detalles']));
    }

    // 6. Insertar pagos
    if (data['pagos'] != null && (data['pagos'] as List).isNotEmpty) {
      await _client.from('pagos').insert(List<Map<String, dynamic>>.from(data['pagos']));
    }
  }
}
