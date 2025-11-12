class Publicacion {
  final String id;
  final String imagenUrl;
  final int likes;
  final String piePagina;
  final String visibilidad;
  final List<String> usuariosLike; // IDs de usuarios que dieron like
  final String usuarioId; // ID del usuario que creó la publicación

  Publicacion({
    required this.id,
    required this.imagenUrl,
    required this.likes,
    required this.piePagina,
    required this.visibilidad,
    this.usuariosLike = const [],
    this.usuarioId = '',
  });

  factory Publicacion.fromMap(String id, Map<String, dynamic> data) {
    try {
      return Publicacion(
        id: id,
        imagenUrl: data['imagen_url'] ?? '',
        likes: data['likes'] ?? 0,
        piePagina: data['pie_pagina'] ?? '',
        visibilidad: data['visibilidad'] ?? 'publica',
        usuariosLike: List<String>.from(data['usuarios_like'] ?? []),
        usuarioId: data['usuarioId'] ?? data['usuario_id'] ?? '', // Buscar ambos nombres
      );
    } catch (e) {
      return Publicacion(
        id: id,
        imagenUrl: '',
        likes: 0,
        piePagina: '',
        visibilidad: 'publica',
        usuariosLike: [],
        usuarioId: '',
      );
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'imagen_url': imagenUrl,
      'likes': likes,
      'pie_pagina': piePagina,
      'visibilidad': visibilidad,
      'usuarios_like': usuariosLike,
      'usuarioId': usuarioId, // Guardar como 'usuarioId' sin guión bajo
    };
  }
}
