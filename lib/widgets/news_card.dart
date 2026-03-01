import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/articulo.dart';
import '../providers/favorites_provider.dart';
import '../screens/detail_screen.dart';

class NewsCard extends StatelessWidget {
  final Articulo articulo;
  const NewsCard({super.key, required this.articulo});

  @override
  Widget build(BuildContext context) {
    // Selector → más eficiente que watch cuando solo necesitas una propiedad
    final esFav = context.select<FavoritesProvider, bool>(
      (p) => p.esFavorito(articulo.id),
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Navegamos pasando el artículo como parámetro al constructor
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailScreen(articulo: articulo),
            // fullscreenDialog: true → animación de modal en iOS
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen con cache
            if (articulo.urlImagen != null)
              CachedNetworkImage(
                imageUrl: articulo.urlImagen!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, _) => const LinearProgressIndicator(),
                errorWidget: (_, _, _) =>
                    const SizedBox(height: 4),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fuente y botón favorito en la misma fila
                  Row(
                    children: [
                      Text(
                        articulo.fuente,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const Spacer(),
                      // Tap en favorito sin navegar (stopPropagation equivalente)
                      GestureDetector(
                        onTap: () => context
                            .read<FavoritesProvider>()
                            .toggleFavorito(articulo),
                        child: Icon(
                          esFav ? Icons.bookmark : Icons.bookmark_border,
                          size: 20,
                          color: esFav
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Título
                  Text(
                    articulo.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Tiempo relativo (getter del modelo)
                  Text(
                    articulo.tiempoRelativo,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
