

class AppConstants {
  AppConstants._();

  // Tu API key de newsapi.org
  static const String newsApiKey = 'APIKEY';
  static const String newsBaseUrl = 'https://newsapi.org/v2';

  // Categorías disponibles de NewsAPI
  static const List<String> categorias = [
    'general',
    'technology',
    'business',
    'sports',
    'health',
    'science',
    'entertainment',
  ];

  // Clave para SharedPreferences
  static const String favoritesKey = 'favoritos_ids';
}
