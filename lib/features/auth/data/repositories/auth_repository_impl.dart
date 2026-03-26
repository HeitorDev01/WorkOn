import 'package:firebase_auth/firebase_auth.dart';
import 'package:workon_dart/features/auth/domain/exceptions/auth_exceptions.dart';
import '../../domain/repositories/auth_repository.dart';

// Removemos a importação do google_sign_in temporariamente para parar o erro

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  
  // Deixamos o GoogleSignIn comentado (desligado) por enquanto
  // final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  AuthRepositoryImpl();

  @override
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  @override
  User? get currentUser => _firebaseAuth.currentUser;

  @override
  Future<User?> signUpWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw CustomAuthException.fromFirebase(e.code);
    } catch (e) {
      throw CustomAuthException('Erro ao criar conta: $e');
    }
  }

  @override
  Future<User?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw CustomAuthException.fromFirebase(e.code);
    } catch (e) {
      throw CustomAuthException('Erro ao iniciar sessão: $e');
    }
  }

  @override
  Future<User?> signInWithGoogle() async {
    // Retornamos um erro amigável enquanto investigamos o bug do editor
    throw CustomAuthException('O login com Google está em manutenção temporária. Use e-mail e palavra-passe.');
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
      // await _googleSignIn.signOut(); // Desligado temporariamente
    } catch (e) {
      throw CustomAuthException('Erro ao terminar sessão.');
    }
  }
}