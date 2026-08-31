import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/supabase_service.dart';

class ProductosProvider extends ChangeNotifier {
  final SupabaseService _service = SupabaseService();
  
  List<Producto> _productos = [];
  final List<String> _categorias = [
    'General',
    'Alimentos',
    'Bebidas',
    'Lacteos',
    'Carnes',
    'Frutas y Verduras',
    'Limpieza',
    'Higiene',
    'Abarrotes',
    'Otros',
  ];
  bool _isLoading = false;
  String? _error;
  String _busqueda = '';
  String _filtroCategoria = '';

  List<Producto> get productos => _productos;
  List<String> get categorias => _categorias;

  void agregarCategoria(String nuevaCategoria) {
    final cat = nuevaCategoria.trim();
    if (cat.isNotEmpty && !_categorias.contains(cat)) {
      _categorias.add(cat);
      notifyListeners();
    }
  }

  void eliminarCategoria(String categoria) {
    if (_categorias.contains(categoria) && _categorias.length > 1) {
      _categorias.remove(categoria);
      notifyListeners();
    }
  }
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get busqueda => _busqueda;
  String get filtroCategoria => _filtroCategoria;

  List<Producto> get productosFiltrados {
    var lista = _productos;
    if (_busqueda.isNotEmpty) {
      lista = lista
          .where((p) => p.nombre.toLowerCase().contains(_busqueda.toLowerCase()))
          .toList();
    }
    if (_filtroCategoria.isNotEmpty) {
      lista = lista.where((p) => p.categoria == _filtroCategoria).toList();
    }
    return lista;
  }

  int get totalProductos => _productos.length;
  int get productosStockBajo => _productos.where((p) => p.stockBajo).length;

  Producto? obtenerProductoPorId(String id) {
    try {
      return _productos.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> cargarProductos() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _productos = await _service.getProductos();
    } catch (e) {
      _error = 'Error al cargar productos: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> buscarProductos(String busqueda) async {
    _busqueda = busqueda;
    notifyListeners();
  }

  Future<void> filtrarPorCategoria(String categoria) async {
    _filtroCategoria = categoria;
    notifyListeners();
  }

  Future<bool> crearProducto(Producto producto) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final nuevo = await _service.crearProducto(producto);
      _productos.add(nuevo);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al crear producto: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizarProducto(Producto producto) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final actualizado = await _service.actualizarProducto(producto);
      final index = _productos.indexWhere((p) => p.id == actualizado.id);
      if (index != -1) {
        _productos[index] = actualizado;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al actualizar producto: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> eliminarProducto(String id) async {
    try {
      await _service.eliminarProducto(id);
      _productos.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al eliminar producto: $e';
      notifyListeners();
      return false;
    }
  }
}
