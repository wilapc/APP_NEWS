class Articulo {
  final String id;           // generado desde url (no viene de la API)
  final String titulo;
  final String? descripcion;
  final String? contenido;
  final String? urlImagen;
  final String url;
  final String fuente;        // viene de source.name
  final String? autor;
  final DateTime? publicadoEn;

  const Articulo({
    required this.id,
    required this.titulo,
    this.descripcion,
    this.contenido,
    this.urlImagen,
    required this.url,
    required this.fuente,
    this.autor,
    this.publicadoEn,
  });

  /// fromJson — parsea la respuesta real de NewsAPI.
  /// Nota cómo accedemos al objeto anidado json['source']['name']
  factory Articulo.fromJson(Map<String, dynamic> json) {
    final url = json['url'] as String? ?? '';
    return Articulo(
      // Usamos la URL como ID único (hashCode → String)
      id: url.hashCode.toString(),
      titulo: json['title'] as String? ?? 'Sin título',
      descripcion: json['description'] as String?,
      contenido: json['content'] as String?,
      urlImagen: json['urlToImage'] as String?,
      url: url,
      // Objeto anidado: accedemos con ['source']?['name']
      fuente: (json['source'] as Map?)?['name'] as String? ?? 'Desconocida',
      autor: json['author'] as String?,
      // Parseamos el string ISO 8601 a DateTime
      publicadoEn: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt'])
          : null,
    );
  }

  /// toJson — para guardar favoritos en SharedPreferences
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': titulo,
    'description': descripcion,
    'urlToImage': urlImagen,
    'url': url,
    'source': {'name': fuente},
    'author': autor,
    'publishedAt': publicadoEn?.toIso8601String(),
  };

  /// Tiempo relativo — "hace 2 horas"
  String get tiempoRelativo {
    if (publicadoEn == null) return 'Fecha desconocida';
    final diff = DateTime.now().difference(publicadoEn!);
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    return 'Hace ${diff.inDays} días';
  }
}
