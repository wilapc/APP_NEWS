import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/news_provider.dart';
import '../providers/favorites_provider.dart';
import '../utils/constants.dart';
import '../widgets/news_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/error_view.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // watch → se suscribe, se redibuja cuando cambia el provider
    final newsProvider = context.watch<NewsProvider>();
    final favCount = context.watch<FavoritesProvider>().count;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Noticias'),
        actions: [
          IconButton(
            icon: Badge(
              label: Text('$favCount'),
              isLabelVisible: favCount > 0,
              child: const Icon(Icons.bookmark_outline),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const FavoritesScreen(),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          _buildSearchBar(newsProvider),
          // Chips de categorías
          _buildCategoryBar(newsProvider),
          // Contenido principal
          Expanded(child: _buildContent(newsProvider)),
        ],
      ),
    );
  }

  Widget _buildSearchBar(NewsProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SearchBar(
        controller: _searchController,
        hintText: 'Buscar noticias...',
        leading: const Icon(Icons.search),
        trailing: [
          if (provider.estaBuscando)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                _searchController.clear();
                // read → no redibuja, solo llama el método
                context.read<NewsProvider>().limpiarBusqueda();
              },
            ),
        ],
        onSubmitted: (query) =>
            context.read<NewsProvider>().buscar(query),
      ),
    );
  }

  Widget _buildCategoryBar(NewsProvider provider) {
    if (provider.estaBuscando) return const SizedBox.shrink();
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: AppConstants.categorias.length,
        itemBuilder: (context, i) {
          final cat = AppConstants.categorias[i];
          return CategoryChip(
            label: cat,
            isSelected: cat == provider.categoriaActual,
            onTap: () =>
                context.read<NewsProvider>().cambiarCategoria(cat),
          );
        },
      ),
    );
  }

  Widget _buildContent(NewsProvider provider) {
    if (provider.estaCargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.hayError) {
      return ErrorView(
        message: provider.errorMessage,
        onRetry: () => context.read<NewsProvider>().cargarNoticias(),
      );
    }
    if (provider.articulos.isEmpty) {
      return const Center(child: Text('No hay noticias disponibles'));
    }
    return RefreshIndicator(
      onRefresh: () => context.read<NewsProvider>().cargarNoticias(),
      child: ListView.builder(
        itemCount: provider.articulos.length,
        itemBuilder: (context, i) => NewsCard(
          articulo: provider.articulos[i],
        ),
      ),
    );
  }
}
