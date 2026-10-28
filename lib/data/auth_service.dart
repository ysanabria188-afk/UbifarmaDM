import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  static User? get usuario => FirebaseAuth.instance.currentUser;

  static bool get conGoogle =>
      usuario != null && !usuario!.isAnonymous;

  static Future<User?> iniciarConGoogle() async {
    final auth = FirebaseAuth.instance;
    final proveedor = GoogleAuthProvider();
    final cred = kIsWeb
        ? await auth.signInWithPopup(proveedor)
        : await auth.signInWithProvider(proveedor);
    return cred.user;
  }

  static Future<void> cerrarSesion() => FirebaseAuth.instance.signOut();
}