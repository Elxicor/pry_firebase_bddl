import 'package:firebase_database/firebase_database.dart';
import '../../domain/models/mensaje.dart';

class FirebaseService {
  final DatabaseReference _ref =
      FirebaseDatabase.instance.ref('chats/general');

  // Enviar mensaje
  Future<void> enviarMensaje(Mensaje mensaje) async {
    await _ref.push().set(mensaje.toJson());
  }

  // Stream de mensajes en tiempo real
  Stream<List<Mensaje>> recibirMensajes() {
    return _ref.onValue.map((event) {
      final rawData = event.snapshot.value;
      if (rawData == null) return [];

      if (rawData is Map) {
        final mensajes = rawData.values
            .where((e) => e != null)
            .map((e) => Mensaje.fromJson(Map<dynamic, dynamic>.from(e as Map)))
            .toList();

        mensajes.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        return mensajes;
      }
      return [];
    });
  }

  DatabaseReference get mensajesRef => _ref;
}
