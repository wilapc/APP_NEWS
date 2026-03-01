import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/news_provider.dart';
import 'providers/favorites_provider.dart';
import 'services/news_api_service.dart';
import 'services/storage_service.dart';
import 'screens/home_screen.dart';
import 'utils/app_theme.dart';

/// main() es async porque necesitamos inicializar SharedPreferences
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializamos los servicios ANTES de crear la app
  final storageService = StorageService();
  await storageService.init();

  final apiService = NewsApiService();

  runApp(MyApp(
    apiService: apiService,
    storageService: storageService,
  ));
}

class MyApp extends StatelessWidget {
  final NewsApiService apiService;
  final StorageService storageService;

  const MyApp({
    super.key,
    required this.apiService,
    required this.storageService,
  });

  @override
  Widget build(BuildContext context) {
    // MultiProvider inyecta múltiples providers en el árbol
    return MultiProvider(
      providers: [
        // ChangeNotifierProvider crea y dispone el provider automáticamente
        ChangeNotifierProvider(
          create: (_) => NewsProvider(
            apiService: apiService,
            storageService: storageService,
          )..inicializar(),  // .. = cascade, llama inicializar() al crear
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(
            storageService: storageService,
          )..cargarFavoritos(),
        ),
      ],
      child: MaterialApp(
        title: 'Noticias',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
