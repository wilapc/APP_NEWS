import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/articulo.dart';
import '../utils/constants.dart';

/// Maneja toda la persistencia local.
/// SharedPreferences guarda pares clave-valor simples (String, int, bool, List string).
class StorageService {
  // SharedPreferences es una instancia singleton — se obtiene con getInstance()
  late final SharedPreferences _prefs;

  /// Inicializar ANTES de usarlo (se llama en main)
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ===== FAVORITOS =====

  /// Devuelve los artículos favoritos guardados
  List<Articulo> getFavoritos() {
    // SharedPreferences solo guarda List<String>, así que guardamos JSON
    final jsonList = _prefs.getStringList(AppConstants.favoritesKey) ?? [];
    return jsonList
        .map((jsonStr) {
          try {
            return Articulo.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
          } catch (_) {
            return null;
          }
        })
        .whereType<Articulo>()  // Filtra los nulls
        .toList();
  }

  /// Guarda todos los favoritos
  Future<void> saveFavoritos(List<Articulo> favoritos) async {
    final jsonList = favoritos
        .map((a) => jsonEncode(a.toJson()))
        .toList();
    await _prefs.setStringList(AppConstants.favoritesKey, jsonList);
  }

  // ===== ÚLTIMA CATEGORÍA =====

  String getUltimaCategoria() {
    return _prefs.getString('ultima_categoria') ?? 'general';
  }

  Future<void> saveUltimaCategoria(String categoria) async {
    await _prefs.setString('ultima_categoria', categoria);
  }
}
