import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color azulEscuro = Color(0xFF0A2540);
    const Color areia = Color(0xFFE6D5B8);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Perfil e Configurações', style: TextStyle(color: areia)),
        backgroundColor: azulEscuro,
        iconTheme: IconThemeData(color: areia),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(radius: 50, backgroundColor: azulEscuro.withOpacity(0.1), child: Icon(Icons.person, size: 50, color: azulEscuro)),
                  CircleAvatar(radius: 18, backgroundColor: areia, child: Icon(Icons.camera_alt, size: 18, color: azulEscuro)),
                ],
              ),
            ),
            const SizedBox(height: 30),
            TextField(
              decoration: InputDecoration(
                labelText: 'Nome de Utilizador',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.badge, color: azulEscuro),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: azulEscuro, foregroundColor: areia,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {}, // Futuramente: Salvar no Firebase
              child: const Text('Guardar Alterações'),
            ),
          ],
        ),
      ),
    );
  }
}