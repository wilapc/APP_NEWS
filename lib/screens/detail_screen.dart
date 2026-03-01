import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/articulo.dart';
import '../providers/favorites_provider.dart';

/// Pantalla de detalle — recibe el artículo como parámetro de navegación
class DetailScreen extends StatelessWidget {
  final Articulo articulo;  // ← Parámetro pasado desde HomeScreen

  const DetailScreen({super.key, required this.articulo});

  @override
  Widget build(BuildContext context) {
    // Escucha solo si este artículo es favorito (optimizado con Selector)
    final esFav = context.watch<FavoritesProvider>().esFavorito(articulo.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // SliverAppBar → AppBar que se colapsa al hacer scroll
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            actions: [
              IconButton(
                icon: Icon(esFav ? Icons.bookmark : Icons.bookmark_border),
                onPressed: () =>
                    context.read<FavoritesProvider>().toggleFavorito(articulo),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: articulo.urlImagen != null
                  ? CachedNetworkImage(
                      imageUrl: articulo.urlImagen!,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) =>
                          const ColoredBox(color: Colors.grey),
                    )
                  : const ColoredBox(color: Colors.grey),
            ),
          ),
          // Contenido del artículo
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Fuente y tiempo
                Row(
                  children: [
                    Chip(label: Text(articulo.fuente)),
                    const Spacer(),
                    Text(articulo.tiempoRelativo,
                        style: TextStyle(color: Colors.grey[600])),
                  ],
                ),
                const SizedBox(height: 12),
                // Título principal
                Text(
                  articulo.titulo,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                // Autor
                if (articulo.autor != null)
                  Text(
                    'Por ${articulo.autor}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                const Divider(height: 32),
                // Descripción
                if (articulo.descripcion != null)
                  Text(
                    articulo.descripcion!,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                const SizedBox(height: 24),
                // Contenido completo
                if (articulo.contenido != null)
                  Text(
                    articulo.contenido!.replaceAll(RegExp(r'\[\+\d+ chars\]'), ''),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
