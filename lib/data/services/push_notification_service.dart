import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Callback para manejar mensajes en segundo plano
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Maneja el mensaje en background
  debugPrint("Mensaje en background recibido: ${message.messageId}");
}

class PushNotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final DatabaseReference _tokensRef = FirebaseDatabase.instance.ref('tokens');
  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  static Future<void> initializeApp() async {
    // Solicitar permisos para iOS/Web
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Configurar el manejador de mensajes en segundo plano
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Configurar notificaciones locales nativas
    const androidInit = AndroidInitializationSettings('@mipmap/launcher_icon');
    const initSettings = InitializationSettings(android: androidInit);
    await _localNotifications.initialize(settings: initSettings);

    // Escuchar cuando la app está en primer plano
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Mensaje en primer plano: ${message.notification?.title}');
      if (message.notification != null) {
        mostrarNotificacionNativa(
          message.notification!.title ?? 'Nuevo Mensaje',
          message.notification!.body ?? '',
        );
      }
    });

    // Registrar el token cuando el usuario inicie sesión
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user != null) {
        _registrarToken();
      }
    });
    
    // Actualizar el token si cambia
    _messaging.onTokenRefresh.listen((newToken) {
      _guardarTokenEnBaseDeDatos(newToken);
    });
  }

  static Future<void> _registrarToken() async {
    try {
      final token = await _messaging.getToken();
      if (token != null) {
        debugPrint('FCM Token: $token');
        await _guardarTokenEnBaseDeDatos(token);
      }
    } catch (e) {
      debugPrint('Error al obtener el FCM token: $e');
    }
  }

  static Future<void> _guardarTokenEnBaseDeDatos(String token) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // Guardar el token asociado al usuario
      await _tokensRef.child(user.uid).set({
        'token': token,
        'updatedAt': ServerValue.timestamp,
      });
    }
  }

  // Método para lanzar notificación nativa tipo WhatsApp
  static Future<void> mostrarNotificacionNativa(String titulo, String cuerpo) async {
    const androidDetails = AndroidNotificationDetails(
      'game_chat_channel',
      'Notificaciones de Chat',
      channelDescription: 'Canal para mensajes directos del chat',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      // Usamos el icono de la app generado por flutter_launcher_icons
      icon: '@mipmap/launcher_icon',
      largeIcon: DrawableResourceAndroidBitmap('@mipmap/launcher_icon'),
      color: Color(0xFF00FF66), // Verde Neón
    );
    
    const notifDetails = NotificationDetails(android: androidDetails);
    
    // Mostramos la notificación con un ID aleatorio o basado en tiempo
    await _localNotifications.show(
      id: DateTime.now().millisecond,
      title: titulo,
      body: cuerpo,
      notificationDetails: notifDetails,
    );
  }
}
