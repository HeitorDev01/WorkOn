import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:workon_dart/features/auth/presentation/home_screen.dart';
import 'package:workon_dart/features/auth/presentation/login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // Esta linha "ouve" o Firebase 24h por dia
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Enquanto o Firebase pensa, mostramos a carregar
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: Color(0xFF0A2540))),
          );
        }

        // Se o Firebase diz que TEMOS um utilizador válido -> Vai para a Home
        if (snapshot.hasData) {
          return const HomeScreen();
        }

        // Se NÃO TEMOS utilizador -> Vai para o Login
        return const LoginScreen();
      },
    );
  }
}