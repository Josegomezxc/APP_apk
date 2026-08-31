import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;
  
  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<bool> verificarPin(String pin) async {
    try {
      final data = await _client
          .from('profiles')
          .select('pin_hash')
          .limit(1)
          .maybeSingle();

      if (data == null) return false;
      
      final hashAlmacenado = data['pin_hash'];
      final hashIngresado = _hashPin(pin);
      
      return hashAlmacenado == hashIngresado;
    } catch (e) {
      return false;
    }
  }

  Future<bool> existeAdmin() async {
    try {
      final data = await _client
          .from('profiles')
          .select('id')
          .limit(1)
          .maybeSingle();
      return data != null;
    } catch (e) {
      return false;
    }
  }

  Future<void> crearAdmin({
    required String pin,
    required String nombre,
    required String negocioNombre,
  }) async {
    await _client.from('profiles').insert({
      'pin_hash': _hashPin(pin),
      'nombre': nombre,
      'negocio_nombre': negocioNombre,
    });
  }

  Future<void> cambiarPin(String pinActual, String pinNuevo) async {
    final esValido = await verificarPin(pinActual);
    if (!esValido) {
      throw Exception('PIN actual incorrecto');
    }

    await _client
        .from('profiles')
        .update({'pin_hash': _hashPin(pinNuevo)})
        .neq('pin_hash', '');
  }

  Future<Map<String, dynamic>?> getProfile() async {
    try {
      return await _client
          .from('profiles')
          .select()
          .limit(1)
          .maybeSingle();
    } catch (e) {
      return null;
    }
  }

  Future<void> actualizarPerfil({
    required String nombre,
    required String negocioNombre,
  }) async {
    final profile = await getProfile();
    if (profile != null) {
      await _client.from('profiles').update({
        'nombre': nombre,
        'negocio_nombre': negocioNombre,
      }).eq('id', profile['id']);
    } else {
      await _client.from('profiles').insert({
        'nombre': nombre,
        'negocio_nombre': negocioNombre,
        'pin_hash': _hashPin('1234'),
      });
    }
  }
}
