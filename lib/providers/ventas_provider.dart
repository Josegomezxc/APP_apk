import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../models/cliente.dart';
import '../models/venta.dart';
import '../models/venta_detalle.dart';
import '../models/pago.dart';
import '../services/supabase_service.dart';

class ItemCarrito {
  final Producto producto;
  int cantidad;

  ItemCarrito({required this.producto, this.cantidad = 1});

  double get subtotal => producto.precio * cantidad;
}

class VentasProvider extends ChangeNotifier {
  final SupabaseService _service = SupabaseService();
  
  final List<ItemCarrito> _carrito = [];
  String _tipoPago = 'contado';
  Cliente? _clienteSeleccionado;
  double _dineroRecibido = 0;
  bool _isLoading = false;
  String? _error;

  List<ItemCarrito> get carrito => _carrito;
  String get tipoPago => _tipoPago;
  Cliente? get clienteSeleccionado => _clienteSeleccionado;
  double get dineroRecibido => _dineroRecibido;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get totalCarrito =>
      _carrito.fold<double>(0, (sum, item) => sum + item.subtotal);

  double get vuelto {
    if (_dineroRecibido <= 0) return 0;
    final vuelto = _dineroRecibido - totalCarrito;
    return vuelto > 0 ? vuelto : 0;
  }

  bool get puedeConfirmar {
    if (_carrito.isEmpty) return false;
    if (_tipoPago == 'fiado' && _clienteSeleccionado == null) return false;
    if (_tipoPago == 'contado' && _dineroRecibido < totalCarrito) return false;
    return true;
  }

  int get cantidadItems =>
      _carrito.fold<int>(0, (sum, item) => sum + item.cantidad);

  // ============ CARRITO ============
  void agregarProducto(Producto producto) {
    final index = _carrito.indexWhere((i) => i.producto.id == producto.id);
    if (index != -1) {
      if (_carrito[index].cantidad < producto.stock) {
        _carrito[index].cantidad++;
      }
    } else {
      _carrito.add(ItemCarrito(producto: producto));
    }
    notifyListeners();
  }

  void removerProducto(String productoId) {
    _carrito.removeWhere((i) => i.producto.id == productoId);
    notifyListeners();
  }

  void actualizarCantidad(String productoId, int cantidad) {
    final index = _carrito.indexWhere((i) => i.producto.id == productoId);
    if (index != -1) {
      if (cantidad <= 0) {
        _carrito.removeAt(index);
      } else {
        _carrito[index].cantidad = cantidad;
      }
      notifyListeners();
    }
  }

  void limpiarCarrito() {
    _carrito.clear();
    _tipoPago = 'contado';
    _clienteSeleccionado = null;
    _dineroRecibido = 0;
    notifyListeners();
  }

  // ============ PAGO ============
  void setTipoPago(String tipo) {
    _tipoPago = tipo;
    notifyListeners();
  }

  void setClienteSeleccionado(Cliente? cliente) {
    _clienteSeleccionado = cliente;
    notifyListeners();
  }

  void setDineroRecibido(double cantidad) {
    _dineroRecibido = cantidad;
    notifyListeners();
  }

  // ============ CONFIRMAR VENTA ============
  Future<Venta?> confirmarVenta() async {
    if (!puedeConfirmar) return null;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final venta = Venta(
        clienteId: _clienteSeleccionado?.id,
        tipo: _tipoPago,
        total: totalCarrito,
        pagado: _tipoPago == 'contado' ? totalCarrito : 0,
        vuelto: _tipoPago == 'contado' ? vuelto : 0,
      );

      final detalles = _carrito.map((item) {
        return VentaDetalle(
          ventaId: '',
          productoId: item.producto.id!,
          cantidad: item.cantidad,
          precioUnitario: item.producto.precio,
          subtotal: item.subtotal,
        );
      }).toList();

      final resultado = await _service.crearVenta(
        venta: venta,
        detalles: detalles,
      );

      limpiarCarrito();
      _isLoading = false;
      notifyListeners();
      return resultado['venta'] as Venta;
    } catch (e) {
      _error = 'Error al confirmar venta: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // ============ COBRAR ============
  Future<Pago?> registrarPago({
    required String clienteId,
    required double monto,
    String notas = '',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final pago = Pago(
        clienteId: clienteId,
        monto: monto,
        notas: notas,
      );

      final pagoCreado = await _service.registrarPago(pago);
      _isLoading = false;
      notifyListeners();
      return pagoCreado;
    } catch (e) {
      _error = 'Error al registrar pago: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }
}
