import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/producto.dart';
import '../models/cliente.dart';
import '../models/venta.dart';
import '../models/venta_detalle.dart';
import '../models/pago.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  SupabaseClient get client => _client;

  // ============ PRODUCTOS ============
  Future<List<Producto>> getProductos({String? busqueda, String? categoria}) async {
    var query = _client.from('productos').select().eq('activo', true);

    if (busqueda != null && busqueda.isNotEmpty) {
      query = query.ilike('nombre', '%$busqueda%');
    }
    if (categoria != null && categoria.isNotEmpty) {
      query = query.eq('categoria', categoria);
    }

    final data = await query.order('nombre');
    return data.map((e) => Producto.fromMap(e)).toList();
  }

  Future<Producto> getProducto(String id) async {
    final data = await _client.from('productos').select().eq('id', id).single();
    return Producto.fromMap(data);
  }

  Future<Producto> crearProducto(Producto producto) async {
    final data = await _client
        .from('productos')
        .insert(producto.toMap())
        .select()
        .single();
    return Producto.fromMap(data);
  }

  Future<Producto> actualizarProducto(Producto producto) async {
    final data = await _client
        .from('productos')
        .update(producto.toMap())
        .eq('id', producto.id!)
        .select()
        .single();
    return Producto.fromMap(data);
  }

  Future<void> eliminarProducto(String id) async {
    await _client.from('productos').update({'activo': false}).eq('id', id);
  }

  // ============ CLIENTES ============
  Future<List<Cliente>> getClientes({String? busqueda}) async {
    var query = _client.from('clientes').select();

    if (busqueda != null && busqueda.isNotEmpty) {
      query = query.ilike('nombre', '%$busqueda%');
    }

    final data = await query.order('nombre');
    return data.map((e) => Cliente.fromMap(e)).toList();
  }

  Future<Cliente> getCliente(String id) async {
    final data = await _client.from('clientes').select().eq('id', id).single();
    return Cliente.fromMap(data);
  }

  Future<Cliente> crearCliente(Cliente cliente) async {
    final data = await _client
        .from('clientes')
        .insert(cliente.toMap())
        .select()
        .single();
    return Cliente.fromMap(data);
  }

  Future<Cliente> actualizarCliente(Cliente cliente) async {
    final data = await _client
        .from('clientes')
        .update(cliente.toMap())
        .eq('id', cliente.id!)
        .select()
        .single();
    return Cliente.fromMap(data);
  }

  Future<void> eliminarCliente(String id) async {
    await _client.from('clientes').delete().eq('id', id);
  }

  // ============ VENTAS ============
  Future<List<Venta>> getVentas({String? clienteId, String? tipo, DateTime? desde, DateTime? hasta}) async {
    var query = _client.from('ventas').select('*, clientes(nombre)');

    if (clienteId != null) {
      query = query.eq('cliente_id', clienteId);
    }
    if (tipo != null) {
      query = query.eq('tipo', tipo);
    }
    if (desde != null) {
      query = query.gte('fecha', desde.toIso8601String());
    }
    if (hasta != null) {
      query = query.lte('fecha', hasta.toIso8601String());
    }

    final data = await query.order('fecha', ascending: false);
    return data.map((e) => Venta.fromMap(e)).toList();
  }

  Future<List<VentaDetalle>> getVentaDetalles(String ventaId) async {
    final data = await _client
        .from('venta_detalles')
        .select('*, productos(nombre)')
        .eq('venta_id', ventaId);
    return data.map((e) => VentaDetalle.fromMap(e)).toList();
  }

  Future<Map<String, dynamic>> crearVenta({
    required Venta venta,
    required List<VentaDetalle> detalles,
  }) async {
    final ventaData = await _client
        .from('ventas')
        .insert(venta.toMap())
        .select()
        .single();

    final ventaCreada = Venta.fromMap(ventaData);

    final detallesConVentaId = detalles.map((d) {
      return VentaDetalle(
        ventaId: ventaCreada.id!,
        productoId: d.productoId,
        cantidad: d.cantidad,
        precioUnitario: d.precioUnitario,
        subtotal: d.subtotal,
      ).toMap();
    }).toList();

    await _client.from('venta_detalles').insert(detallesConVentaId);

    for (var detalle in detalles) {
      await _client.rpc('decrementar_stock', params: {
        'producto_id': detalle.productoId,
        'cantidad': detalle.cantidad,
      });
    }

    if (venta.esFiado && venta.clienteId != null) {
      await _client.rpc('incrementar_fiado', params: {
        'cliente_id': venta.clienteId,
        'monto': venta.total,
      });
    }

    return {'venta': ventaCreada, 'detalles': detalles};
  }

  // ============ PAGOS ============
  Future<List<Pago>> getPagos({String? clienteId}) async {
    var query = _client.from('pagos').select('*, clientes(nombre)');

    if (clienteId != null) {
      query = query.eq('cliente_id', clienteId);
    }

    final data = await query.order('fecha', ascending: false);
    return data.map((e) => Pago.fromMap(e)).toList();
  }

  Future<Pago> registrarPago(Pago pago) async {
    final data = await _client
        .from('pagos')
        .insert(pago.toMap())
        .select()
        .single();

    await _client.rpc('decrementar_fiado', params: {
      'cliente_id': pago.clienteId,
      'monto': pago.monto,
    });

    return Pago.fromMap(data);
  }

  // ============ REPORTES ============
  Future<double> getTotalVentasHoy() async {
    final hoy = DateTime.now();
    final inicio = DateTime(hoy.year, hoy.month, hoy.day);
    final fin = inicio.add(const Duration(days: 1));

    final data = await _client
        .from('ventas')
        .select('total')
        .gte('fecha', inicio.toIso8601String())
        .lt('fecha', fin.toIso8601String());

    return data.fold<double>(0, (sum, e) => sum + (e['total'] ?? 0).toDouble());
  }

  Future<double> getTotalCobradoHoy() async {
    final hoy = DateTime.now();
    final inicio = DateTime(hoy.year, hoy.month, hoy.day);
    final fin = inicio.add(const Duration(days: 1));

    final data = await _client
        .from('pagos')
        .select('monto')
        .gte('fecha', inicio.toIso8601String())
        .lt('fecha', fin.toIso8601String());

    return data.fold<double>(0, (sum, e) => sum + (e['monto'] ?? 0).toDouble());
  }

  Future<double> getTotalFiadosPendientes() async {
    final data = await _client.from('clientes').select('total_fiado');
    return data.fold<double>(0, (sum, e) => sum + (e['total_fiado'] ?? 0).toDouble());
  }

  Future<int> getProductosStockBajo() async {
    final data = await _client
        .from('productos')
        .select('id')
        .eq('activo', true)
        .lte('stock', 5);
    return data.length;
  }

  Future<List<Map<String, dynamic>>> getVentasPorDia({int dias = 7}) async {
    final desde = DateTime.now().subtract(Duration(days: dias));
    final data = await _client
        .from('ventas')
        .select('fecha, total, tipo')
        .gte('fecha', desde.toIso8601String())
        .order('fecha');

    return List<Map<String, dynamic>>.from(data);
  }

  Future<List<Map<String, dynamic>>> getProductosMasVendidos({int limite = 10}) async {
    final data = await _client.rpc('productos_mas_vendidos', params: {
      'limite': limite,
    });
    return List<Map<String, dynamic>>.from(data);
  }
}
