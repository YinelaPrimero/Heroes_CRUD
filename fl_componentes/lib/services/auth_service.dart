import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:fl_componentes/utils/environment.dart';
import 'package:fl_componentes/models/models.dart';

class AuthService extends ChangeNotifier {
  final storage = const FlutterSecureStorage();
  UsuarioModel? _currentUser;

  UsuarioModel? get currentUser => _currentUser;

  Future<String?> createUser({
    required String nombre,
    required String correo,
    required String password,
    String img = "https://img.freepik.com/vector-gratis/circulo-azul-usuario-blanco_78370-4707.jpg?semt=ais_incoming&w=740&q=80",
    String rol = "USER_ROLE",
    bool google = false,
  }) async {
    final Map<String, dynamic> authData = {
      'nombre': nombre,
      'correo': correo,
      'password': password,
      'img': img,
      'rol': rol,
      'google': google,
    };

    try {
      final url = Uri.parse(Environment.usuariosEndpoint);
      final resp = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(authData),
      );

      final Map<String, dynamic> decodedResp = json.decode(resp.body);

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        if (decodedResp['ok'] == true) {
          if (decodedResp.containsKey('usuario')) {
            _currentUser = UsuarioModel.fromMap(decodedResp['usuario']);
            notifyListeners();
          }
          return null;
        }
      }

      if (decodedResp.containsKey('errors')) {
        final List<dynamic> errores = decodedResp['errors'];
        if (errores.isNotEmpty) {
          final error = errores.first;
          return error['msg'] ?? 'Error desconocido';
        }
      }

      return decodedResp['msg'] ?? 'Error al crear usuario';
    } catch (e) {
      return 'Error de conexión: $e';
    }
  }

  Future<String?> login(String correo, String password) async {
    final Map<String, dynamic> authData = {
      'correo': correo,
      'password': password,
    };

    try {
      final url = Uri.parse(Environment.loginEndpoint);
      final resp = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(authData),
      );

      final Map<String, dynamic> decodedResp = json.decode(resp.body);

      if (resp.statusCode == 200) {
        if (decodedResp['ok'] == true) {
          if (decodedResp.containsKey('token')) {
            await storage.write(key: 'token', value: decodedResp['token']);
          }

          if (decodedResp.containsKey('usuario')) {
            _currentUser = UsuarioModel.fromMap(decodedResp['usuario']);
            // Guardar usuario en storage para restaurarlo después
            await storage.write(key: 'user', value: json.encode(_currentUser!.toMap()));
            notifyListeners();
          }

          return null;
        }
      }

      if (decodedResp.containsKey('errors')) {
        final List<dynamic> errores = decodedResp['errors'];
        if (errores.isNotEmpty) {
          final error = errores.first;
          return error['msg'] ?? 'Error desconocido';
        }
      }

      return decodedResp['msg'] ?? 'Error en la autenticación';
    } catch (e) {
      return 'Error de conexión: $e';
    }
  }

  Future<void> logout() async {
    await storage.delete(key: 'token');
    await storage.delete(key: 'user');
    _currentUser = null;
    notifyListeners();
  }

  Future<String> readToken() async {
    return await storage.read(key: 'token') ?? '';
  }

  Future<bool> isLoggedIn() async {
    final token = await readToken();
    return token.isNotEmpty;
  }

  bool get isAdmin => _currentUser?.isAdmin ?? false;

  bool get isUser => _currentUser?.isUser ?? false;

  String get userRole => _currentUser?.rol ?? '';

  Future<bool> checkAuthStatus() async {
    final token = await readToken();
    if (token.isEmpty) {
      _currentUser = null;
      notifyListeners();
      return false;
    }

    try {
      // Restaurar usuario desde storage
      final userJson = await storage.read(key: 'user');
      if (userJson != null) {
        _currentUser = UsuarioModel.fromJson(userJson);
      }

      // Verificar el token haciendo una petición a heroes
      final url = Uri.parse(Environment.heroesEndpoint);
      final resp = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'x-token': token,
        },
      );

      if (resp.statusCode == 200) {
        // Token válido
        notifyListeners();
        return true;
      }

      // Token inválido o expirado
      await logout();
      return false;
    } catch (e) {
      debugPrint('Error checking auth status: $e');
      // Si hay error de conexión, intentamos usar el usuario guardado
      if (_currentUser != null) {
        notifyListeners();
        return true;
      }
      return false;
    }
  }
}