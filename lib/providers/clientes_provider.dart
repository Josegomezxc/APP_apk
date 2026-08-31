import 'package:flutter/material.dart';
import '../models/cliente.dart';
import '../models/venta.dart';
import '../models/venta_detalle.dart';
import '../models/pago.dart';
import '../services/supabase_service.dart';

class ClientesProvider extends ChangeNotifier {
  final SupabaseService _service = SupabaseService();
  
  List<Cliente> _clientes = [];
  bool _isLoading = false;
  String? _error;
  String _busqueda = '';

  List<Cliente> get clientes => _clientes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get busqueda => _busqueda;

  List<Cliente> get clientesFiltrados {
    if (_busqueda.isEmpty) return _clientes;
    return _clientes
        .where((c) => c.nombre.toLowerCase().contains(_busqueda.toLowerCase()))
        .toList();
  }

  List<Cliente> get clientesConDeuda =>
      _clientes.where((c) => c.tieneDeuda).toList()
        ..sort((a, b) => b.totalFiado.compareTo(a.totalFiado));

  int get totalClientes => _clientes.length;
  double get totalFiadosPendientes =>
      _clientes.fold<double>(0, (sum, c) => sum + c.totalFiado);

  Future<void> cargarClientes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _clientes = await _service.getClientes();
    } catch (e) {
      _error = 'Error al cargar clientes: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  void buscarClientes(String busqueda) {
    _busqueda = busqueda;
    notifyListeners();
  }

  Future<Cliente?> getCliente(String id) async {
    try {
      return await _service.getCliente(id);
    } catch (e) {
      _error = 'Error al obtener cliente: $e';
      notifyListeners();
      return null;
    }
  }

  Future<bool> crearCliente(Cliente cliente) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final nuevo = await _service.crearCliente(cliente);
      _clientes.add(nuevo);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al crear cliente: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizarCliente(Cliente cliente) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final actualizado = await _service.actualizarCliente(cliente);
      final index = _clientes.indexWhere((c) => c.id == actualizado.id);
      if (index != -1) {
        _clientes[index] = actualizado;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al actualizar cliente: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> eliminarCliente(String id) async {
    try {
      await _service.eliminarCliente(id);
      _clientes.removeWhere((c) => c.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al eliminar cliente: $e';
      notifyListeners();
      return false;
    }
  }

  Future<List<Venta>> getVentasCliente(String clienteId) async {
    try {
      return await _service.getVentas(clienteId: clienteId, tipo: 'fiado');
    } catch (e) {
      _error = 'Error al cargar ventas: $e';
      notifyListeners();
      return [];
    }
  }

  Future<List<VentaDetalle>> getDetallesVenta(String ventaId) async {
    try {
      return await _service.getVentaDetalles(ventaId);
    } catch (e) {
      _error = 'Error al cargar detalles: $e';
      notifyListeners();
      return [];
    }
  }

  Future<List<Pago>> getPagosCliente(String clienteId) async {
    try {
      return await _service.getPagos(clienteId: clienteId);
    } catch (e) {
      _error = 'Error al cargar pagos: $e';
      notifyListeners();
      return [];
    }
  }
}
