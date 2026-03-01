import 'package:flutter/foundation.dart';
import '../models/articulo.dart';
import '../services/storage_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final StorageService _storageService;

  FavoritesProvider({required StorageService storageService})
      : _storageService = storageService;

  List<Articulo> _favoritos = [];

  List<Articulo> get favoritos => List.unmodifiable(_favoritos);
  int get count => _favoritos.length;

  /// Verificar si un artículo es favorito
  bool esFavorito(String articuloId) {
    return _favoritos.any((a) => a.id == articuloId);
  }

  /// Carga favoritos desde SharedPreferences al iniciar
  void cargarFavoritos() {
    _favoritos = _storageService.getFavoritos();
    notifyListeners();
  }

  /// Toggle: agrega si no está, elimina si está
  Future<void> toggleFavorito(Articulo articulo) async {
    if (esFavorito(articulo.id)) {
      _favoritos.removeWhere((a) => a.id == articulo.id);
    } else {
      _favoritos.add(articulo);
    }
    // Persiste el nuevo estado
    await _storageService.saveFavoritos(_favoritos);
    notifyListeners();
  }
}
