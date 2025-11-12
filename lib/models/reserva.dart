import 'package:cloud_firestore/cloud_firestore.dart';

class Reserva {
  final String id;
  final String estadoReserva;
  final DateTime fechaReserva;

  Reserva({
    required this.id,
    required this.estadoReserva,
    required this.fechaReserva,
  });

  factory Reserva.fromMap(String id, Map<String, dynamic> data) {
    try {
      final fechaData = data['fecha_reserva'];
      DateTime fecha;
      
      if (fechaData is Timestamp) {
        fecha = fechaData.toDate();
      } else if (fechaData is String) {
        fecha = DateTime.parse(fechaData);
      } else {
        fecha = DateTime.now();
      }
      
      return Reserva(
        id: id,
        estadoReserva: data['estado_reserva'] ?? 'Activo',
        fechaReserva: fecha,
      );
    } catch (e) {
      return Reserva(
        id: id,
        estadoReserva: 'Activo',
        fechaReserva: DateTime.now(),
      );
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'estado_reserva': estadoReserva,
      'fecha_reserva': Timestamp.fromDate(fechaReserva),
    };
  }
}
