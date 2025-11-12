class Usuario {
  final String id;
  final String nombre;
  final String correo;
  final String telefono;
  final String fotoPerfil;
  final String tipoCuenta;
  final String contrasena;
  final String rol;

  Usuario({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.telefono,
    required this.fotoPerfil,
    required this.tipoCuenta,
    required this.contrasena,
    required this.rol,
  });

  factory Usuario.fromMap(String id, Map<String, dynamic> data) {
    return Usuario(
      id: id,
      nombre: data['nombre'] ?? '',
      correo: data['correo'] ?? '',
      telefono: data['telefono'] ?? '',
      fotoPerfil: data['foto_perfil'] ?? '',
      tipoCuenta: data['tipo_cuenta'] ?? '',
      contrasena: data['contraseña'] ?? '',
      rol: data['rol'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'correo': correo,
      'telefono': telefono,
      'foto_perfil': fotoPerfil,
      'tipo_cuenta': tipoCuenta,
      'contraseña': contrasena,
      'rol': rol,
    };
  }
}
