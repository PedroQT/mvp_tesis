import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/barberia.dart';

class BarberiaService {
  static final _ref = FirebaseFirestore.instance.collection('barberia');

  static Stream<Barberia?> watchBarberiaById(String id) {
    return _ref.doc(id).snapshots().map((doc) {
      if (doc.exists) {
        return Barberia.fromMap(doc.id, doc.data()!);
      }
      return null;
    });
  }

  /// Obtiene todas las barberías
  static Future<List<Barberia>> getBarberias() async {
    final snapshot = await _ref.get();
    return snapshot.docs
        .map((doc) => Barberia.fromMap(doc.id, doc.data()))
        .toList();
  }

  /// Agrega una nueva barbería
  static Future<void> addBarberia(Barberia barberia) async {
    await _ref.add(barberia.toMap());
  }

  /// Actualiza una barbería existente
  static Future<void> updateBarberia(Barberia barberia) async {
    await _ref.doc(barberia.id).update(barberia.toMap());
  }

  /// Obtiene una barbería por su ID
  static Future<Barberia?> getBarberiaById(String id) async {
    final doc = await _ref.doc(id).get();
    if (doc.exists) {
      return Barberia.fromMap(doc.id, doc.data()!);
    }
    return null;
  }

  /// Elimina una barbería
  static Future<void> deleteBarberia(String id) async {
    await _ref.doc(id).delete();
  }

  /// Observa los cambios en la colección de barberías
  /// y devuelve una lista de barberías actualizada
  static Stream<List<Barberia>> watchBarberias() {
    return _ref.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Barberia.fromMap(doc.id, doc.data()))
          .toList();
    });
  }
}
