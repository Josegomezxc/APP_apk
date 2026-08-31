import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class ReportesProvider extends ChangeNotifier {
  final SupabaseService _service = SupabaseService();
  
  double _ventasHoy = 0;
  double _cobradoHoy = 0;
  double _fiadosPendientes = 0;
  int _productosStockBajo = 0;
  List<Map<String, dynamic>> _ventasPorDia = [];
  List<Map<String, dynamic>> _productosMasVendidos = [];
  bool _isLoading = false;
  String? _error;

  double get ventasHoy => _ventasHoy;
  double get cobradoHoy => _cobradoHoy;
  double get fiadosPendientes => _fiadosPendientes;
  int get productosStockBajo => _productosStockBajo;
  List<Map<String, dynamic>> get ventasPorDia => _ventasPorDia;
  List<Map<String, dynamic>> get productosMasVendidos => _productosMasVendidos;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get gananciaEstimada => _ventasHoy * 0.3;

  Future<void> cargarDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Cada llamada con try-catch individual
      try {
        _ventasHoy = await _service.getTotalVentasHoy();
      } catch (e) {
        debugPrint('Error ventas hoy: $e');
      }

      try {
        _cobradoHoy = await _service.getTotalCobradoHoy();
      } catch (e) {
        debugPrint('Error cobrado hoy: $e');
      }

      try {
        _fiadosPendientes = await _service.getTotalFiadosPendientes();
      } catch (e) {
        debugPrint('Error fiados: $e');
      }

      try {
        _productosStockBajo = await _service.getProductosStockBajo();
      } catch (e) {
        debugPrint('Error stock bajo: $e');
      }

      try {
        _ventasPorDia = await _service.getVentasPorDia(dias: 7);
      } catch (e) {
        debugPrint('Error ventas por día: $e');
      }

      try {
        _productosMasVendidos = await _service.getProductosMasVendidos(limite: 5);
      } catch (e) {
        debugPrint('Error productos más vendidos: $e');
      }
    } catch (e) {
      _error = 'Error al cargar reportes: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> cargarVentasPorDia({int dias = 30}) async {
    try {
      _ventasPorDia = await _service.getVentasPorDia(dias: dias);
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar ventas: $e';
      notifyListeners();
    }
  }
}
