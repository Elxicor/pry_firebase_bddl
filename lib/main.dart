import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'presentation/themes/app_theme.dart';
import 'presentation/views/home_view.dart';
import 'presentation/views/login_view.dart';
import 'presentation/providers/auth_provider.dart';
import 'data/services/push_notification_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inicializar Notificaciones Push
  await PushNotificationService.initializeApp(navigatorKey);

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Gamer Chat Room',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.gamerTheme,
      home: authState.when(
        data: (user) {
          if (user != null) {
            return const HomeView();
          }
          return const LoginView();
        },
        loading: () => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: AppTheme.neonCyan),
          ),
        ),
        error: (e, trace) => const Scaffold(
          body: Center(
            child: Text('Error al inicializar la aplicación', style: TextStyle(color: Colors.red)),
          ),
        ),
      ),
    );
  }
}
