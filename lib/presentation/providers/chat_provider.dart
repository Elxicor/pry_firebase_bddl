import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/firebase_service.dart';
import '../../domain/models/mensaje.dart';

final firebaseServiceProvider =
    Provider<FirebaseService>((ref) => FirebaseService());

final mensajesProvider = StreamProvider.family<List<Mensaje>, String>((ref, chatId) {
  final service = ref.watch(firebaseServiceProvider);
  return service.recibirMensajes(chatId: chatId);
});

final usuariosProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final firebaseService = ref.read(firebaseServiceProvider);
  return firebaseService.obtenerUsuarios();
});

final unreadProvider = StreamProvider.family<Map<String, bool>, String>((ref, uid) {
  final firebaseService = ref.read(firebaseServiceProvider);
  return firebaseService.obtenerNoLeidos(uid);
});
