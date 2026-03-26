import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepository {
  /// Retorna um fluxo (Stream) com o estado atual do utilizador (logado ou não)
  Stream<User?> get authStateChanges;

  /// Retorna o utilizador atualmente logado, se existir
  User? get currentUser;

  /// Registo com E-mail e Palavra-passe
  Future<User?> signUpWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Início de sessão com E-mail e Palavra-passe
  Future<User?> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Início de sessão com o Google
  Future<User?> signInWithGoogle();

  /// Terminar sessão
  Future<void> signOut();
}