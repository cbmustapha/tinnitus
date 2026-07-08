import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =====================
  // INSCRIPTION
  // =====================
  Future<void> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required DateTime birthDate,
    required String country,
    String? phone,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _db.collection('users').doc(cred.user!.uid).set({
        'firstName': firstName,
        'lastName': lastName,
        'birthDate': birthDate,
        'country': country,
        'phone': phone,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  // =====================
  // CONNEXION
  // =====================
  Future<void> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  // =====================
  // ERREURS HUMAINES
  // =====================
  Exception _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'network-request-failed':
        return Exception(
          "Impossible de se connecter. Vérifiez votre connexion Internet.",
        );
      case 'email-already-in-use':
        return Exception(
          "Un compte existe déjà avec cette adresse email.",
        );
      case 'invalid-email':
        return Exception(
          "Adresse email invalide.",
        );
      case 'weak-password':
        return Exception(
          "Mot de passe trop faible (minimum 6 caractères).",
        );
      case 'user-not-found':
        return Exception(
          "Aucun compte trouvé avec cet email.",
        );
      case 'wrong-password':
        return Exception(
          "Mot de passe incorrect.",
        );
      default:
        return Exception(
          "Une erreur est survenue. Réessayez plus tard.",
        );
    }
  }
}
