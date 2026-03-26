import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
// IMPORTANTE: Ajuste o caminho para o seu repositório!
import '../../auth/data/repositories/auth_repository_impl.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepository = AuthRepositoryImpl();
    // Vai buscar o utilizador que está atualmente logado
    final user = authRepository.currentUser;

    final Color azulEscuro = const Color(0xFF0A2540);
    final Color areia = const Color(0xFFE6D5B8);

    return Scaffold(
      backgroundColor: Colors.white, // Fundo claro para a área de trabalho
      appBar: AppBar(
        backgroundColor: azulEscuro,
        title: Text('WorkOn Dashboard', style: TextStyle(color: areia)),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: areia),
            tooltip: 'Terminar Sessão',
            onPressed: () async {
              // Chama a função de logout do nosso repositório
              await authRepository.signOut();
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 100, color: azulEscuro),
            const SizedBox(height: 24),
            Text(
              'Bem-vindo ao WorkOn!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: azulEscuro,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Sessão iniciada como:\n${user?.email ?? "Utilizador desconhecido"}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}