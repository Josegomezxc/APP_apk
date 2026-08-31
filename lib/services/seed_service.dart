import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/producto.dart';
import '../models/cliente.dart';

class SeedService {
  final SupabaseClient _client;

  SeedService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  Future<void> sembrarDatosDePrueba() async {
    final random = Random(42); // Seed para resultados consistentes

    // 1. Limpiar datos anteriores de la demo si existen
    try {
      final existingProds = await _client.from('productos').select('id');
      if (existingProds.isNotEmpty) {
        await _client.from('venta_detalles').delete().neq('id', '00000000-0000-0000-0000-000000000000');
        await _client.from('pagos').delete().neq('id', '00000000-0000-0000-0000-000000000000');
        await _client.from('ventas').delete().neq('id', '00000000-0000-0000-0000-000000000000');
        await _client.from('clientes').delete().neq('id', '00000000-0000-0000-0000-000000000000');
        await _client.from('productos').delete().neq('id', '00000000-0000-0000-0000-000000000000');
      }
    } catch (_) {}

    // 2. Insertar Productos variados
    final listaProductos = [
      Producto(nombre: 'Arroz Extra 1kg', precio: 3.80, stock: 45, categoria: 'Abarrotes'),
      Producto(nombre: 'Aceite Vegetal 900ml', precio: 6.50, stock: 22, categoria: 'Abarrotes'),
      Producto(nombre: 'Azúcar Rubia 1kg', precio: 3.20, stock: 38, categoria: 'Abarrotes'),
      Producto(nombre: 'Fideos Spaguetti 500g', precio: 1.80, stock: 55, categoria: 'Abarrotes'),
      Producto(nombre: 'Atún en Trocitos 170g', precio: 4.20, stock: 30, categoria: 'Abarrotes'),
      Producto(nombre: 'Leche Evaporada 400g', precio: 3.50, stock: 4, categoria: 'Lacteos'), // Stock bajo
      Producto(nombre: 'Pan de Molde Blanco', precio: 4.80, stock: 3, categoria: 'General'), // Stock bajo
      Producto(nombre: 'Avena Precocida 500g', precio: 2.50, stock: 25, categoria: 'Abarrotes'),
      Producto(nombre: 'Gaseosa Coca-Cola 1.5L', precio: 5.50, stock: 28, categoria: 'Bebidas'),
      Producto(nombre: 'Gaseosa Inca Kola 1.5L', precio: 5.50, stock: 32, categoria: 'Bebidas'),
      Producto(nombre: 'Agua Mineral Sin Gas 2.5L', precio: 2.80, stock: 40, categoria: 'Bebidas'),
      Producto(nombre: 'Cerveza Pilsen 620ml', precio: 5.00, stock: 48, categoria: 'Bebidas'),
      Producto(nombre: 'Jugo Néctar Durazno 1L', precio: 3.90, stock: 15, categoria: 'Bebidas'),
      Producto(nombre: 'Queso Fresco 500g', precio: 8.50, stock: 10, categoria: 'Lacteos'),
      Producto(nombre: 'Mantequilla 200g', precio: 4.50, stock: 12, categoria: 'Lacteos'),
      Producto(nombre: 'Yogurt Fresa 1L', precio: 5.20, stock: 14, categoria: 'Lacteos'),
      Producto(nombre: 'Detergente Polvo 800g', precio: 6.80, stock: 18, categoria: 'Limpieza'),
      Producto(nombre: 'Jabón de Tocador 120g', precio: 2.20, stock: 50, categoria: 'Higiene'),
      Producto(nombre: 'Papel Higiénico x4 rollos', precio: 4.20, stock: 35, categoria: 'Higiene'),
      Producto(nombre: 'Lavavajillas Líquido 500ml', precio: 3.80, stock: 2, categoria: 'Limpieza'), // Stock bajo
    ];

    List<Producto> productosCreados = [];
    for (var prod in listaProductos) {
      final res = await _client.from('productos').insert(prod.toMap()).select().single();
      productosCreados.add(Producto.fromMap(res));
    }

    // 3. Insertar Clientes con saldos fiados
    final listaClientes = [
      Cliente(nombre: 'Carlos Mendoza', telefono: '987654321', direccion: 'Av. Principal 123', totalFiado: 48.50),
      Cliente(nombre: 'Ana Rosa Gómez', telefono: '912345678', direccion: 'Calle Los Olivos 45', totalFiado: 112.00),
      Cliente(nombre: 'Roberto Morales', telefono: '955443221', direccion: 'Jr. La Unión 88', totalFiado: 0.00),
      Cliente(nombre: 'María Elena Castro', telefono: '944112334', direccion: 'Av. Sol 502', totalFiado: 76.20),
      Cliente(nombre: 'Jorge Vargas', telefono: '933221100', direccion: 'Pasaje Las Flores 12', totalFiado: 25.00),
      Cliente(nombre: 'Lucía Benítez', telefono: '977889900', direccion: 'Calle San Martín 230', totalFiado: 0.00),
    ];

    List<Cliente> clientesCreados = [];
    for (var cli in listaClientes) {
      final res = await _client.from('clientes').insert(cli.toMap()).select().single();
      clientesCreados.add(Cliente.fromMap(res));
    }

    // 4. Generar Ventas e Historial de los últimos 30 días (Bulk Insert)
    final now = DateTime.now();
    List<Map<String, dynamic>> ventasParaInsertar = [];
    List<List<Map<String, dynamic>>> detallesPorVentaTemp = [];
    List<Map<String, dynamic>> pagosParaInsertar = [];

    for (int dayOffset = 30; dayOffset >= 0; dayOffset--) {
      final fechaDia = now.subtract(Duration(days: dayOffset));
      final cantidadVentas = dayOffset == 0 ? 5 : (2 + random.nextInt(4));

      for (int i = 0; i < cantidadVentas; i++) {
        final esFiado = random.nextDouble() < 0.25;
        final cliente = esFiado
            ? clientesCreados[random.nextInt(clientesCreados.length)]
            : (random.nextBool() ? clientesCreados[random.nextInt(clientesCreados.length)] : null);

        final numItems = 1 + random.nextInt(4);
        double totalVenta = 0;
        List<Map<String, dynamic>> detallesDeEstaVenta = [];

        for (int j = 0; j < numItems; j++) {
          final prod = productosCreados[random.nextInt(productosCreados.length)];
          final cant = 1 + random.nextInt(3);
          final subtotal = prod.precio * cant;
          totalVenta += subtotal;

          detallesDeEstaVenta.add({
            'producto_id': prod.id,
            'cantidad': cant,
            'precio_unit': prod.precio,
            'subtotal': subtotal,
          });
        }

        final horaVenta = DateTime(
          fechaDia.year,
          fechaDia.month,
          fechaDia.day,
          8 + random.nextInt(12),
          random.nextInt(60),
        );

        final pagado = esFiado ? 0.0 : (totalVenta + (random.nextBool() ? 0 : 5.0));
        final vuelto = esFiado ? 0.0 : (pagado > totalVenta ? pagado - totalVenta : 0.0);

        ventasParaInsertar.add({
          'cliente_id': cliente?.id,
          'tipo': esFiado ? 'fiado' : 'contado',
          'total': totalVenta,
          'pagado': pagado,
          'vuelto': vuelto,
          'fecha': horaVenta.toIso8601String(),
        });

        detallesPorVentaTemp.add(detallesDeEstaVenta);

        if (!esFiado && cliente != null && random.nextDouble() < 0.15) {
          final montoAbono = (10 + random.nextInt(30)).toDouble();
          pagosParaInsertar.add({
            'cliente_id': cliente.id,
            'monto': montoAbono,
            'notas': 'Abono a cuenta',
            'fecha': horaVenta.toIso8601String(),
          });
        }
      }
    }

    // Bulk insert de todas las ventas
    final resVentas = await _client.from('ventas').insert(ventasParaInsertar).select('id');

    List<Map<String, dynamic>> todosLosDetalles = [];
    for (int i = 0; i < resVentas.length; i++) {
      final ventaId = resVentas[i]['id'] as String;
      for (var det in detallesPorVentaTemp[i]) {
        det['venta_id'] = ventaId;
        todosLosDetalles.add(det);
      }
    }

    // Bulk insert de todos los detalles
    if (todosLosDetalles.isNotEmpty) {
      await _client.from('venta_detalles').insert(todosLosDetalles);
    }

    // Pago de fiado registrado HOY para el dashboard
    final clienteConFiado = clientesCreados.firstWhere((c) => c.totalFiado > 0);
    pagosParaInsertar.add({
      'cliente_id': clienteConFiado.id,
      'monto': 35.00,
      'notas': 'Abono a cuenta hoy',
      'fecha': now.toIso8601String(),
    });

    // Bulk insert de pagos
    if (pagosParaInsertar.isNotEmpty) {
      await _client.from('pagos').insert(pagosParaInsertar);
    }
  }
}
