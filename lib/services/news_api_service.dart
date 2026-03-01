import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/articulo.dart';
import '../utils/constants.dart';

/// Servicio que encapsula todas las llamadas a NewsAPI.
/// Es una clase con estado mínimo — solo necesita el cliente http.
class NewsApiService {
  // Inyectamos el cliente — facilita los tests
  final http.Client _client;

  NewsApiService({http.Client? client})
      : _client = client ?? http.Client();

  /// Obtiene los titulares principales por categoría y país.
  Future<List<Articulo>> getTopHeadlines({
    String categoria = 'general',
    String pais = 'us',
    int pagina = 1,
  }) async {
    final uri = Uri.parse(
      '${AppConstants.newsBaseUrl}/top-headlines'
      '?category=$categoria'
      '&country=$pais'
      '&pageSize=20'
      '&page=$pagina'
      '&apiKey=${AppConstants.newsApiKey}',
    );

    try {
      final response = await _client.get(uri).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final articulos = data['articles'] as List<dynamic>;
        return articulos
            .map((json) => Articulo.fromJson(json as Map<String, dynamic>))
            .where((a) => a.titulo != '[Removed]')  // Filtra artículos eliminados
            .toList();
      }

      if (response.statusCode == 401) {
        throw const NewsApiException('API key inválida');
      }
      if (response.statusCode == 429) {
        throw const NewsApiException('Límite de requests alcanzado');
      }

      throw NewsApiException('Error del servidor: ${response.statusCode}');

    } on NewsApiException {
      rethrow;  // Propagamos nuestras excepciones customizadas
    } catch (e) {
      throw NewsApiException('Error de conexión: $e');
    }
  }

  /// Busca artículos por término.
  Future<List<Articulo>> buscar(String query) async {
    if (query.trim().isEmpty) return [];

    final uri = Uri.parse(
      '${AppConstants.newsBaseUrl}/everything'
      '?q=${Uri.encodeComponent(query)}'
      '&sortBy=publishedAt'
      '&pageSize=20'
      '&apiKey=${AppConstants.newsApiKey}',
    );

    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) throw NewsApiException('Error: ${response.statusCode}');
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final articulos = data['articles'] as List<dynamic>;
      return articulos
          .map((j) => Articulo.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw NewsApiException('Error buscando: $e');
    }
  }
}

/// Excepción customizada — buena práctica para errores de dominio
class NewsApiException implements Exception {
  final String message;
  const NewsApiException(this.message);

  @override
  String toString() => 'NewsApiException: $message';
}
