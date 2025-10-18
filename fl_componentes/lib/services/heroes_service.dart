import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:fl_componentes/utils/environment.dart';
import 'package:fl_componentes/models/models.dart';

class HeroesService extends ChangeNotifier {
  final storage = const FlutterSecureStorage();
  final List<HeroModel> heroes = [];
  bool isLoading = true;
  HeroModel? selectedHero;

  HeroesService() {
    loadHeroes();
  }

  Future<String> _getToken() async {
    return await storage.read(key: 'token') ?? '';
  }

  Future<void> loadHeroes() async {
    isLoading = true;
    notifyListeners();

    try {
      final token = await _getToken();
      final url = Uri.parse(Environment.heroesEndpoint);

      final resp = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'x-token': token,
        },
      );

      if (resp.statusCode == 200) {
        final Map<String, dynamic> decodedData = json.decode(resp.body);

        if (decodedData['ok'] == true && decodedData.containsKey('data')) {
          heroes.clear();
          final List<dynamic> heroesData = decodedData['data'];

          for (var heroData in heroesData) {
            final hero = HeroModel.fromMap(heroData);
            if (hero.estado ?? true) {
              heroes.add(hero);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading heroes: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  Future<String?> createHero(HeroModel hero) async {
    try {
      final token = await _getToken();

      debugPrint('=== CREATE HERO DEBUG ===');
      debugPrint('Token presente: ${token.isNotEmpty}');

      if (token.isEmpty) {
        return 'No hay sesión activa. Por favor, inicia sesión nuevamente.';
      }

      final heroMap = hero.toMap();
      debugPrint('Hero data to send: $heroMap');

      final url = Uri.parse(Environment.heroesEndpoint);
      debugPrint('URL: $url');

      final resp = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'x-token': token,
        },
        body: json.encode(heroMap),
      );

      debugPrint('Response Status: ${resp.statusCode}');
      debugPrint('Response Body: ${resp.body}');

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        final decodedData = json.decode(resp.body);

        debugPrint('Decoded response: $decodedData');
        debugPrint('Has ok field: ${decodedData.containsKey('ok')}');
        debugPrint('ok value: ${decodedData['ok']}');
        debugPrint('Has data field: ${decodedData.containsKey('data')}');

        if (decodedData['ok'] == true && decodedData.containsKey('data')) {
          try {
            final newHero = HeroModel.fromMap(decodedData['data']);
            heroes.add(newHero);
            notifyListeners();
            debugPrint('Hero created successfully!');
            return null;
          } catch (e) {
            debugPrint('Error parsing hero response: $e');
            return 'Error al procesar la respuesta del servidor: $e';
          }
        } else {
          debugPrint('Response missing ok or data field');
          return 'Respuesta inválida del servidor';
        }
      }

      final decodedData = json.decode(resp.body);

      if (resp.statusCode == 401) {
        return 'Sesión expirada. Por favor, inicia sesión nuevamente.';
      }

      if (resp.statusCode == 403) {
        return 'No tienes permisos para crear héroes.';
      }

      if (decodedData.containsKey('errors')) {
        final List<dynamic> errores = decodedData['errors'];
        if (errores.isNotEmpty) {
          final errorMsg = errores.first['msg'] ?? 'Error desconocido';
          debugPrint('API Error: $errorMsg');
          return errorMsg;
        }
      }

      // Detectar error específico de URL demasiado larga
      if (decodedData.containsKey('err')) {
        final err = decodedData['err'];
        if (err is Map && err.containsKey('original')) {
          final original = err['original'];
          if (original is Map && original['sqlMessage'] != null) {
            final sqlMsg = original['sqlMessage'].toString();
            if (sqlMsg.contains('Data too long for column') && sqlMsg.contains('img')) {
              debugPrint('Error: URL de imagen demasiado larga');
              return 'La URL de la imagen es demasiado larga. Usa una URL directa más corta (máximo 255 caracteres).';
            }
          }
        }
      }

      final errorMsg = decodedData['msg'] ?? 'Error al crear héroe (${resp.statusCode})';
      debugPrint('Error message: $errorMsg');
      return errorMsg;
    } catch (e, stackTrace) {
      debugPrint('Exception in createHero: $e');
      debugPrint('Stack trace: $stackTrace');
      return 'Error de conexión: $e';
    }
  }

  Future<String?> updateHero(HeroModel hero) async {
    if (hero.uid == null) return 'ID del héroe no válido';

    try {
      final token = await _getToken();
      final url = Uri.parse('${Environment.heroesEndpoint}/${hero.uid}');

      final resp = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'x-token': token,
        },
        body: json.encode(hero.toMap()),
      );

      final decodedData = json.decode(resp.body);

      if (resp.statusCode == 200) {
        if (decodedData['ok'] == true && decodedData.containsKey('data')) {
          final updatedHero = HeroModel.fromMap(decodedData['data']);

          final index = heroes.indexWhere((h) => h.uid == updatedHero.uid);
          if (index != -1) {
            heroes[index] = updatedHero;
            notifyListeners();
          }
          return null;
        }
      }

      if (decodedData.containsKey('errors')) {
        final List<dynamic> errores = decodedData['errors'];
        if (errores.isNotEmpty) {
          return errores.first['msg'] ?? 'Error desconocido';
        }
      }

      // Detectar error específico de URL demasiado larga
      if (decodedData.containsKey('err')) {
        final err = decodedData['err'];
        if (err is Map && err.containsKey('original')) {
          final original = err['original'];
          if (original is Map && original['sqlMessage'] != null) {
            final sqlMsg = original['sqlMessage'].toString();
            if (sqlMsg.contains('Data too long for column') && sqlMsg.contains('img')) {
              return 'La URL de la imagen es demasiado larga. Usa una URL directa más corta (máximo 255 caracteres).';
            }
          }
        }
      }

      return decodedData['msg'] ?? 'Error al actualizar héroe';
    } catch (e) {
      return 'Error de conexión: $e';
    }
  }

  Future<String?> deleteHero(String heroId) async {
    try {
      final token = await _getToken();
      final url = Uri.parse('${Environment.heroesEndpoint}/$heroId');

      final resp = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'x-token': token,
        },
      );

      final decodedData = json.decode(resp.body);

      if (resp.statusCode == 200) {
        if (decodedData['ok'] == true) {
          heroes.removeWhere((hero) => hero.uid == heroId);
          notifyListeners();
          return null;
        }
      }

      return decodedData['msg'] ?? 'Error al eliminar héroe';
    } catch (e) {
      return 'Error de conexión: $e';
    }
  }

  void selectHero(HeroModel hero) {
    selectedHero = hero.copy();
    notifyListeners();
  }

  void clearSelectedHero() {
    selectedHero = null;
    notifyListeners();
  }
}