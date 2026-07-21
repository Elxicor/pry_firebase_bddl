import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/firebase_service.dart';
import '../../domain/models/mensaje.dart';

final firebaseServiceProvider =
    Provider<FirebaseService>((ref) => FirebaseService());

final mensajesProvider = StreamProvider<List<Mensaje>>((ref) {
  final service = ref.watch(firebaseServiceProvider);

  return service.mensajesRef.onValue.map((event) {
    final rawData = event.snapshot.value;

    if (rawData == null) return [];

    if (rawData is Map) {
      return rawData.values
          .where((e) => e != null)
          .map((e) => Mensaje.fromJson(Map<dynamic, dynamic>.from(e as Map)))
          .toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    }

    return [];
  });
});
