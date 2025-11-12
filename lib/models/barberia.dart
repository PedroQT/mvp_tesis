class Barberia {
  final String id;
  final String nombre;
  final String descripcion;
  final String direccion;
  final String telefono;
  final String correo;
  final String horarioApertura;
  final String horarioCierre;
  final String imagenLogo;

  Barberia({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.direccion,
    required this.telefono,
    required this.correo,
    required this.horarioApertura,
    required this.horarioCierre,
    required this.imagenLogo,
  });

  factory Barberia.fromMap(String id, Map<String, dynamic> data) {
    return Barberia(
      id: id,
      nombre: data['nombre'] ?? '',
      descripcion: data['descripcion'] ?? '',
      direccion: data['direccion'] ?? '',
      telefono: data['telefono'] ?? '',
      correo: data['correo'] ?? '',
      horarioApertura: data['horario_apertura'] ?? '',
      horarioCierre: data['horario_cierre'] ?? '',
      imagenLogo: data['imagen_logo'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'direccion': direccion,
      'telefono': telefono,
      'correo': correo,
      'horario_apertura': horarioApertura,
      'horario_cierre': horarioCierre,
      'imagen_logo': imagenLogo,
    };
  }
}
