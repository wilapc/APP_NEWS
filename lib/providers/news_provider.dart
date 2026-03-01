import 'package:flutter/foundation.dart';
import '../models/articulo.dart';
import '../services/news_api_service.dart';
import '../services/storage_service.dart';

/// Estado posible de la carga de noticias
enum NewsStatus { initial, loading, success, error }

/// NewsProvider maneja toda la lógica de noticias.
/// Extiende ChangeNotifier para poder notificar cambios a la UI.
class NewsProvider extends ChangeNotifier {
  final NewsApiService _apiService;
  final StorageService _storageService;

  // Constructor con inyección de dependencias
  NewsProvider({
    required NewsApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  // ===== ESTADO PRIVADO =====
  List<Articulo> _articulos = [];
  List<Articulo> _resultadosBusqueda = [];
  NewsStatus _status = NewsStatus.initial;
  String _errorMessage = '';
  String _categoriaActual = 'general';
  bool _estaBuscando = false;

  // ===== GETTERS PÚBLICOS (la UI solo lee, nunca escribe directamente) =====
  List<Articulo> get articulos =>
      _estaBuscando ? _resultadosBusqueda : _articulos;
  NewsStatus get status => _status;
  String get errorMessage => _errorMessage;
  String get categoriaActual => _categoriaActual;
  bool get estaCargando => _status == NewsStatus.loading;
  bool get hayError => _status == NewsStatus.error;
  bool get estaBuscando => _estaBuscando;

  // ===== MÉTODOS PÚBLICOS =====

  /// Carga inicial — llama al iniciar la app
  Future<void> inicializar() async {
    _categoriaActual = _storageService.getUltimaCategoria();
    await cargarNoticias();
  }

  /// Carga noticias de la categoría actual
  Future<void> cargarNoticias() async {
    _status = NewsStatus.loading;
    _estaBuscando = false;
    notifyListeners();  // ← UI muestra loading spinner

    try {
      _articulos = await _apiService.getTopHeadlines(
        categoria: _categoriaActual,
      );
      _status = NewsStatus.success;
    } on NewsApiException catch (e) {
      _status = NewsStatus.error;
      _errorMessage = e.message;
    }

    notifyListeners();  // ← UI muestra noticias o error
  }

  /// Cambia la categoría y recarga
  Future<void> cambiarCategoria(String categoria) async {
    if (categoria == _categoriaActual) return;
    _categoriaActual = categoria;
    // Guardamos la preferencia del usuario
    await _storageService.saveUltimaCategoria(categoria);
    await cargarNoticias();
  }

  /// Busca noticias por término
  Future<void> buscar(String query) async {
    if (query.trim().isEmpty) {
      limpiarBusqueda();
      return;
    }

    _estaBuscando = true;
    _status = NewsStatus.loading;
    notifyListeners();

    try {
      _resultadosBusqueda = await _apiService.buscar(query);
      _status = NewsStatus.success;
    } on NewsApiException catch (e) {
      _status = NewsStatus.error;
      _errorMessage = e.message;
    }
    notifyListeners();
  }

  /// Vuelve a mostrar las noticias normales
  void limpiarBusqueda() {
    _estaBuscando = false;
    _resultadosBusqueda = [];
    _status = NewsStatus.success;
    notifyListeners();
  }
}
