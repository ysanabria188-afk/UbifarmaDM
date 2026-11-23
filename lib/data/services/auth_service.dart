import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  static User? get usuario => FirebaseAuth.instance.currentUser;

  static Stream<User?> get cambiosSesion =>
      FirebaseAuth.instance.authStateChanges();

  static bool get conGoogle => usuario != null && !usuario!.isAnonymous;

  static bool get conClave =>
      usuario?.providerData.any((p) => p.providerId == 'password') ?? false;

  static String? get nombre {
    final n = usuario?.displayName?.trim();
    return (n == null || n.isEmpty) ? null : n;
  }

  static String? get correo => usuario?.email;
  static String? get foto => usuario?.photoURL;

  static Future<User?> iniciarConGoogle() async {
    final auth = FirebaseAuth.instance;
    final proveedor = GoogleAuthProvider();
    final cred = kIsWeb
        ? await auth.signInWithPopup(proveedor)
        : await auth.signInWithProvider(proveedor);
    return cred.user;
  }

  static Future<void> cerrarSesion() => FirebaseAuth.instance.signOut();

  /// Devuelve null si salió bien, o el código de error.
  static Future<String?> cambiarNombre(String nuevo) async {
    try {
      await usuario?.updateDisplayName(nuevo);
      await usuario?.reload();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code;
    }
  }

  static Future<String?> enviarEnlaceClave() async {
    final c = correo;
    if (c == null) return 'sin-correo';
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: c);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code;
    }
  }

  static Future<String?> eliminarCuenta() async {
    try {
      await usuario?.delete();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code;
    }
  }
}
