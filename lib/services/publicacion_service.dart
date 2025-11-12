import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/publicacion.dart';

class PublicacionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'publicacion';

  // Obtener todas las publicaciones como Stream
  Stream<List<Publicacion>> watchPublicaciones() {
    return _firestore
        .collection(collection)
        .snapshots()
        .map((snapshot) {
      final publicaciones = snapshot.docs
          .map((doc) => Publicacion.fromMap(doc.id, doc.data()))
          .toList();
      // Ordenar por likes en memoria (mayor a menor)
      publicaciones.sort((a, b) => b.likes.compareTo(a.likes));
      return publicaciones;
    });
  }

  // Obtener publicaciones por visibilidad
  Stream<List<Publicacion>> watchPublicacionesByVisibilidad(String visibilidad) {
    return _firestore
        .collection(collection)
        .where('visibilidad', isEqualTo: visibilidad)
        .snapshots()
        .map((snapshot) {
      final publicaciones = snapshot.docs
          .map((doc) => Publicacion.fromMap(doc.id, doc.data()))
          .toList();
      publicaciones.sort((a, b) => b.likes.compareTo(a.likes));
      return publicaciones;
    });
  }

  // Obtener solo publicaciones públicas
  Stream<List<Publicacion>> watchPublicacionesPublicas() {
    return watchPublicacionesByVisibilidad('publica');
  }

  // Obtener una publicación por ID
  Future<Publicacion?> getPublicacionById(String id) async {
    try {
      final doc = await _firestore.collection(collection).doc(id).get();
      if (doc.exists) {
        return Publicacion.fromMap(doc.id, doc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Agregar nueva publicación
  Future<void> addPublicacion(Publicacion publicacion) async {
    try {
      await _firestore.collection(collection).add(publicacion.toMap());
    } catch (e) {
      rethrow;
    }
  }

  // Actualizar publicación existente
  Future<void> updatePublicacion(String id, Publicacion publicacion) async {
    try {
      await _firestore.collection(collection).doc(id).update(publicacion.toMap());
    } catch (e) {
      rethrow;
    }
  }

  // Incrementar likes
  Future<void> incrementarLikes(String id) async {
    try {
      await _firestore.collection(collection).doc(id).update({
        'likes': FieldValue.increment(1),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Decrementar likes
  Future<void> decrementarLikes(String id) async {
    try {
      final doc = await _firestore.collection(collection).doc(id).get();
      if (doc.exists) {
        final likes = doc.data()?['likes'] ?? 0;
        if (likes > 0) {
          await _firestore.collection(collection).doc(id).update({
            'likes': FieldValue.increment(-1),
          });
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  // Toggle like (agregar o quitar like de un usuario)
  Future<void> toggleLike(String publicacionId, String usuarioId) async {
    try {
      final docRef = _firestore.collection(collection).doc(publicacionId);
      final doc = await docRef.get();
      
      if (doc.exists) {
        final data = doc.data();
        final usuariosLike = List<String>.from(data?['usuarios_like'] ?? []);
        
        if (usuariosLike.contains(usuarioId)) {
          // Quitar like
          await docRef.update({
            'usuarios_like': FieldValue.arrayRemove([usuarioId]),
            'likes': FieldValue.increment(-1),
          });
        } else {
          // Agregar like
          await docRef.update({
            'usuarios_like': FieldValue.arrayUnion([usuarioId]),
            'likes': FieldValue.increment(1),
          });
        }
      }
    } catch (e) {
      // Si el campo no existe, lo creamos
      try {
        await _firestore.collection(collection).doc(publicacionId).set({
          'usuarios_like': [usuarioId],
        }, SetOptions(merge: true));
      } catch (e2) {
        rethrow;
      }
    }
  }

  // Eliminar publicación
  Future<void> deletePublicacion(String id) async {
    try {
      await _firestore.collection(collection).doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }
}
