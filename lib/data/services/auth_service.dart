import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Stream para escuchar cambios en el estado de autenticación
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  
  // Obtener el usuario actual
  User? get currentUser => _auth.currentUser;

  Future<void> _saveUserToDatabase(User user) async {
    final ref = FirebaseDatabase.instance.ref('users/${user.uid}');
    await ref.update({
      'uid': user.uid,
      'email': user.email ?? 'Sin Correo',
      'displayName': user.displayName ?? user.email?.split('@')[0] ?? 'Anónimo',
    });
    
    // Iniciar sistema de presencia
    FirebaseService().gestionarPresencia(user.uid);
  }

  // Iniciar sesión con Correo y Contraseña
  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        await _saveUserToDatabase(credential.user!);
      }
      return credential;
    } catch (e) {
      rethrow;
    }
  }

  // Registrar con Correo y Contraseña
  Future<UserCredential?> registerWithEmailAndPassword(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        await _saveUserToDatabase(credential.user!);
      }
      return credential;
    } catch (e) {
      rethrow;
    }
  }

  // Iniciar sesión con Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Intentar iniciar sesión con Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // El usuario canceló el login

      // Obtener los detalles de autenticación de la solicitud
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Crear una nueva credencial
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Iniciar sesión en Firebase con la credencial de Google
      final credentialResult = await _auth.signInWithCredential(credential);
      if (credentialResult.user != null) {
        await _saveUserToDatabase(credentialResult.user!);
      }
      return credentialResult;
    } catch (e) {
      rethrow;
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    if (currentUser != null) {
      final ref = FirebaseDatabase.instance.ref('users/${currentUser!.uid}/presencia');
      await ref.update({
        'estado': 'desconectado',
        'ultimaVez': ServerValue.timestamp,
      });
    }
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
