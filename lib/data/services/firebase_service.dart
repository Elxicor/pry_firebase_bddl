import 'package:firebase_database/firebase_database.dart';
import '../../domain/models/mensaje.dart';

class FirebaseService {
  // Enviar mensaje
  Future<void> enviarMensaje(Mensaje mensaje, {String chatId = 'general', String? currentUid}) async {
    final ref = FirebaseDatabase.instance.ref('chats/$chatId');
    await ref.push().set(mensaje.toJson());

    // Lógica para marcar como no leído al receptor
    if (chatId.contains('_') && currentUid != null) {
      final ids = chatId.split('_');
      final receiverId = ids.firstWhere((id) => id != currentUid, orElse: () => '');
      if (receiverId.isNotEmpty) {
        final unreadRef = FirebaseDatabase.instance.ref('users/$receiverId/unread/$currentUid');
        await unreadRef.set(true);
      }
    }
  }

  // Marcar chat como leído
  Future<void> marcarChatComoLeido(String myUid, String otherUid) async {
    final unreadRef = FirebaseDatabase.instance.ref('users/$myUid/unread/$otherUid');
    await unreadRef.set(false);
  }

  // Stream de mensajes en tiempo real
  Stream<Map<String, bool>> obtenerNoLeidos(String myUid) {
    final ref = FirebaseDatabase.instance.ref('users/$myUid/unread');
    return ref.onValue.map((event) {
      final rawData = event.snapshot.value;
      if (rawData == null) return {};

      if (rawData is Map) {
        return rawData.map((key, value) => MapEntry(key.toString(), value == true));
      }
      return {};
    });
  }

  // Stream de mensajes en tiempo real
  Stream<List<Mensaje>> recibirMensajes({String chatId = 'general'}) {
    final ref = FirebaseDatabase.instance.ref('chats/$chatId');
    return ref.onValue.map((event) {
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

  // Stream de usuarios
  Stream<List<Map<String, dynamic>>> obtenerUsuarios() {
    final ref = FirebaseDatabase.instance.ref('users');
    return ref.onValue.map((event) {
      final rawData = event.snapshot.value;
      if (rawData == null) return [];

      if (rawData is Map) {
        return rawData.values
            .where((e) => e != null)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
      return [];
    });
  }

  // Sistema de Presencia
  void gestionarPresencia(String uid) {
    final connectedRef = FirebaseDatabase.instance.ref('.info/connected');
    final myPresenceRef = FirebaseDatabase.instance.ref('users/$uid/presencia');

    connectedRef.onValue.listen((event) {
      final isConnected = event.snapshot.value as bool? ?? false;
      if (isConnected) {
        // Cuando nos desconectamos, establecer en_linea = false y guardar la hora
        myPresenceRef.onDisconnect().set({
          'estado': 'desconectado',
          'ultimaVez': ServerValue.timestamp,
        }).then((_) {
          // Y ahora estamos en línea
          myPresenceRef.set({
            'estado': 'en_linea',
            'ultimaVez': ServerValue.timestamp,
          });
        });
      }
    });
  }
}
