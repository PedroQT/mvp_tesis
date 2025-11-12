import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario.dart';

class UsuarioService {
  static final _ref = FirebaseFirestore.instance.collection('usuarios');

  static Stream<Usuario?> watchUsuarioById(String id) {
    return _ref.doc(id).snapshots().map((doc) {
      if (doc.exists) {
        return Usuario.fromMap(doc.id, doc.data()!);
      }
      return null;
    });
  }

  /// Obtiene todos los usuarios
  static Future<List<Usuario>> getUsuarios() async {
    final snapshot = await _ref.get();
    return snapshot.docs
        .map((doc) => Usuario.fromMap(doc.id, doc.data()))
        .toList();
  }

  /// Obtiene solo los usuarios con rol "Barbero"
  static Future<List<Usuario>> getBarberos() async {
    final snapshot = await _ref.where('rol', isEqualTo: 'Barbero').get();
    return snapshot.docs
        .map((doc) => Usuario.fromMap(doc.id, doc.data()))
        .toList();
  }

  /// Agrega un nuevo usuario
  static Future<void> addUsuario(Usuario usuario) async {
    await _ref.add(usuario.toMap());
  }

  /// Actualiza un usuario existente
  static Future<void> updateUsuario(Usuario usuario) async {
    await _ref.doc(usuario.id).update(usuario.toMap());
  }

  /// Obtiene un usuario por su ID
  static Future<Usuario?> getUsuarioById(String id) async {
    final doc = await _ref.doc(id).get();
    if (doc.exists) {
      return Usuario.fromMap(doc.id, doc.data()!);
    }
    return null;
  }

  /// Elimina un usuario
  static Future<void> deleteUsuario(String id) async {
    await _ref.doc(id).delete();
  }

  /// Observa los cambios en la colección de usuarios
  /// y devuelve una lista de usuarios actualizada
  static Stream<List<Usuario>> watchUsuarios() {
    return _ref.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Usuario.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  /// Observa solo los usuarios con rol "Barbero"
  static Stream<List<Usuario>> watchBarberos() {
    return _ref.where('rol', isEqualTo: 'Barbero').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Usuario.fromMap(doc.id, doc.data()))
          .toList();
    });
  }
}
