import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reserva.dart';

class ReservaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'reservas';

  // Obtener todas las reservas como Stream (sin orderBy para evitar índice)
  Stream<List<Reserva>> watchReservas() {
    return _firestore
        .collection(collection)
        .snapshots()
        .map((snapshot) {
      final reservas = snapshot.docs
          .map((doc) => Reserva.fromMap(doc.id, doc.data()))
          .toList();
      // Ordenar en memoria
      reservas.sort((a, b) => b.fechaReserva.compareTo(a.fechaReserva));
      return reservas;
    });
  }

  // Obtener reservas por estado
  Stream<List<Reserva>> watchReservasByEstado(String estado) {
    return _firestore
        .collection(collection)
        .where('estado_reserva', isEqualTo: estado)
        .snapshots()
        .map((snapshot) {
      final reservas = snapshot.docs
          .map((doc) => Reserva.fromMap(doc.id, doc.data()))
          .toList();
      // Ordenar en memoria
      reservas.sort((a, b) => b.fechaReserva.compareTo(a.fechaReserva));
      return reservas;
    });
  }

  // Obtener una reserva por ID
  Future<Reserva?> getReservaById(String id) async {
    try {
      final doc = await _firestore.collection(collection).doc(id).get();
      if (doc.exists) {
        return Reserva.fromMap(doc.id, doc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Agregar nueva reserva
  Future<void> addReserva(Reserva reserva) async {
    try {
      await _firestore.collection(collection).add(reserva.toMap());
    } catch (e) {
      rethrow;
    }
  }

  // Actualizar reserva existente
  Future<void> updateReserva(String id, Reserva reserva) async {
    try {
      await _firestore.collection(collection).doc(id).update(reserva.toMap());
    } catch (e) {
      rethrow;
    }
  }

  // Actualizar solo el estado de la reserva
  Future<void> updateEstadoReserva(String id, String nuevoEstado) async {
    try {
      await _firestore.collection(collection).doc(id).update({
        'estado_reserva': nuevoEstado,
      });
    } catch (e) {
      rethrow;
    }
  }

  // Eliminar reserva
  Future<void> deleteReserva(String id) async {
    try {
      await _firestore.collection(collection).doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }
}
