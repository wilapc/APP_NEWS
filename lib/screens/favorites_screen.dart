import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/news_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Los favoritos ya están cargados desde SharedPreferences en main()
    final favoritos = context.watch<FavoritesProvider>().favoritos;

    return Scaffold(
      appBar: AppBar(
        title: Text('Guardados (${favoritos.length})'),
      ),
      body: favoritos.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_border, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No tienes noticias guardadas'),
                ],
              ),
            )
          : ListView.builder(
              itemCount: favoritos.length,
              itemBuilder: (context, i) => NewsCard(
                articulo: favoritos[i],
              ),
            ),
    );
  }
}
