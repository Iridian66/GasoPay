
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Registra al usuario en Firebase Authentication
  Future<UserModel> registerUser({
    required String nombres,
    required String apellidoPaterno,
    required String apellidoMaterno,
    required String curp,
    required String correo,
    required String password,
  }) async {
    // Crea la cuenta de autenticación.
    final credential =
        await _auth.createUserWithEmailAndPassword(
      email: correo,
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('No se pudo crear la cuenta.');
    }

    // Construye el perfil del usuario.
    final newUser = UserModel(
      uid: user.uid,
      nombres: nombres.trim().toUpperCase(),
      apellidoPaterno: apellidoPaterno.trim().toUpperCase(),
      apellidoMaterno: apellidoMaterno.trim().toUpperCase(),
      curp: curp.trim().toUpperCase(),
      correo: correo.trim().toLowerCase(),
      fechaRegistro: DateTime.now(),
    );

    // Guarda el perfil en Firestore.
    await _firestore
        .collection('usuarios')
        .doc(user.uid)
        .set(newUser.toMap());

    return newUser;
  }

  // Iniciar sesión
  Future<UserCredential> loginUser({
    required String correo,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: correo.trim().toLowerCase(),
      password: password,
    );
  }

  // Cerrar sesión
  Future<void> logout() async {
    await _auth.signOut();
  }
}
