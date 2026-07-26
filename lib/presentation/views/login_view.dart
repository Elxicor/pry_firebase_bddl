import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/auth_provider.dart';
import '../themes/app_theme.dart';
import '../../data/services/push_notification_service.dart';

class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isRegistering = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    
    // Capturamos el ScaffoldMessenger ANTES de cualquier operación asíncrona
    final messenger = ScaffoldMessenger.of(context);

    if (email.isEmpty || password.isEmpty) {
      _showError(messenger, 'Por favor, llena todos los campos');
      return;
    }

    setState(() => _isLoading = true);
    final authService = ref.read(authServiceProvider);

    try {
      if (_isRegistering) {
        await authService.registerWithEmailAndPassword(email, password);
      } else {
        await authService.signInWithEmailAndPassword(email, password);
      }
      PushNotificationService.mostrarNotificacionNativa('Gamer Chat Room', 'Ingreso de sesión exitoso');
      _showSuccess(messenger, 'Ingreso de sesión exitoso');
    } catch (e) {
      _showError(messenger, 'Error: Verifica tus credenciales.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _googleSignIn() async {
    // Capturamos el ScaffoldMessenger ANTES del await
    final messenger = ScaffoldMessenger.of(context);
    
    setState(() => _isLoading = true);
    final authService = ref.read(authServiceProvider);

    try {
      await authService.signInWithGoogle();
      PushNotificationService.mostrarNotificacionNativa('Gamer Chat Room', 'Ingreso de sesión exitoso a Gamer Chat Room');
      _showSuccess(messenger, 'Ingreso de sesión exitoso');
    } catch (e) {
      _showError(messenger, 'Error al iniciar sesión con Google.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(ScaffoldMessengerState messenger, String message) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppTheme.neonPink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showSuccess(ScaffoldMessengerState messenger, String message) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: AppTheme.neonGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.background, Color(0xFF1A1F35)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Ícono Neón
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.surface,
                      boxShadow: AppTheme.neonGlow(AppTheme.neonCyan, blur: 20),
                      border: Border.all(color: AppTheme.neonCyan.withValues(alpha: 0.5), width: 2),
                    ),
                    child: const Icon(
                      Icons.sports_esports,
                      size: 64,
                      color: AppTheme.neonCyan,
                    ),
                  ),
                  const SizedBox(height: 30),
                  
                  // Título
                  Text(
                    'GAMER CHAT ROOM',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.rajdhani(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 2,
                      shadows: [
                        Shadow(color: AppTheme.neonPurple, blurRadius: 15),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _isRegistering ? 'Únete al Lobby' : 'Ingresa a la Sala',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Campos de Texto
                  TextField(
                    controller: _emailController,
                    style: GoogleFonts.inter(color: Colors.white),
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'Correo Electrónico',
                      prefixIcon: Icon(Icons.email_outlined, color: AppTheme.neonPurple),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _passwordController,
                    style: GoogleFonts.inter(color: Colors.white),
                    obscureText: true,
                    decoration: const InputDecoration(
                      hintText: 'Contraseña',
                      prefixIcon: Icon(Icons.lock_outline, color: AppTheme.neonPurple),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Botón Principal
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.neonPurple, AppTheme.neonCyan],
                          ),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: AppTheme.neonGlow(AppTheme.neonCyan, blur: 15),
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Text(
                                  _isRegistering ? 'REGISTRARSE' : 'INICIAR SESIÓN',
                                  style: GoogleFonts.orbitron(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),

                  // Botón de Google
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _googleSignIn,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.textSecondary, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      icon: const Icon(Icons.g_mobiledata, size: 36, color: Colors.white),
                      label: Text(
                        'Continuar con Google',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Cambio de Modo (Login/Registro)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isRegistering = !_isRegistering;
                      });
                    },
                    child: RichText(
                      text: TextSpan(
                        text: _isRegistering
                            ? '¿Ya tienes una cuenta? '
                            : '¿Nuevo en el lobby? ',
                        style: GoogleFonts.inter(color: AppTheme.textSecondary),
                        children: [
                          TextSpan(
                            text: _isRegistering ? 'Inicia Sesión' : 'Regístrate',
                            style: GoogleFonts.inter(
                              color: AppTheme.neonCyan,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
