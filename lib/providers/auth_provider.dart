import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  bool _isLoading = false;
  bool _isAuthenticated = false;
  bool _adminExists = false;
  int _attempts = 0;
  String? _error;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  bool get adminExists => _adminExists;
  int get attempts => _attempts;
  String? get error => _error;

  Future<void> verificarAdminExistente() async {
    _isLoading = true;
    notifyListeners();
    
    _adminExists = await _authService.existeAdmin();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> verificarPin(String pin) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final esValido = await _authService.verificarPin(pin);
    
    if (esValido) {
      _isAuthenticated = true;
      _attempts = 0;
    } else {
      _attempts++;
      _error = 'PIN incorrecto. Intentos restantes: ${3 - _attempts}';
    }

    _isLoading = false;
    notifyListeners();
    return esValido;
  }

  Future<void> crearAdmin({
    required String pin,
    required String nombre,
    required String negocioNombre,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.crearAdmin(
        pin: pin,
        nombre: nombre,
        negocioNombre: negocioNombre,
      );
      _adminExists = true;
      _isAuthenticated = true;
    } catch (e) {
      _error = 'Error al crear administrador: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> cambiarPin(String pinActual, String pinNuevo) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.cambiarPin(pinActual, pinNuevo);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    _attempts = 0;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
