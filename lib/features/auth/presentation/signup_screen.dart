import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:workon_dart/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:workon_dart/features/auth/domain/repositories/auth_repository.dart';


class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  // Variável para guardar a data de nascimento escolhida
  DateTime? _selectedDate;

  final AuthRepository _authRepository = AuthRepositoryImpl();
  bool _isLoading = false;

  final Color azulEscuro = const Color(0xFF0A2540);
  final Color areia = const Color(0xFFE6D5B8);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Função para abrir o Calendário (DatePicker)
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000), // Data inicial padrão
      firstDate: DateTime(1900),   // Idade máxima
      lastDate: DateTime.now(),    // Não pode nascer no futuro
      builder: (context, child) {
        // Estilizando o calendário com as nossas cores!
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: azulEscuro,
              onPrimary: areia,
              onSurface: azulEscuro,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _criarConta() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, preencha todos os campos e a data de nascimento.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Cria o utilizador no Firebase Auth
      final user = await _authRepository.signUpWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (user != null) {
        // 2. Atualiza o perfil do Firebase com o Nome do utilizador
        await user.updateDisplayName(name);
        
        // (No futuro, é aqui que gravamos a Data de Nascimento no Firestore)

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Conta criada com sucesso! Bem-vindo, $name.'),
              backgroundColor: Colors.green,
            ),
          );
          // Volta para a tela de Login ou vai direto para a Home
          Navigator.pop(context); 
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Formata a data para mostrar no botão (DD/MM/AAAA)
    String dataFormatada = _selectedDate == null
        ? 'Selecionar Data de Nascimento'
        : '${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}';

    return Scaffold(
      backgroundColor: azulEscuro,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: areia), // Botão de voltar na cor areia
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Criar Conta',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: areia,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Junte-se ao WorkOn e profissionalize o seu negócio.',
                style: TextStyle(fontSize: 16, color: areia.withOpacity(0.8)),
              ),
              const SizedBox(height: 32),

              // Campo Nome Completo
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words, // Capitaliza cada palavra
                style: const TextStyle(color: Colors.white),
                decoration: _buildInputDecoration('Nome Completo', Icons.person_outline),
              ),
              const SizedBox(height: 16),

              // Campo E-mail
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: Colors.white),
                decoration: _buildInputDecoration('E-mail', Icons.email_outlined),
              ),
              const SizedBox(height: 16),

              // Botão para escolher Data de Nascimento (Fica com cara de TextField)
              InkWell(
                onTap: () => _selectDate(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: areia.withOpacity(0.4)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_outlined, color: areia),
                      const SizedBox(width: 12),
                      Text(
                        dataFormatada,
                        style: TextStyle(
                          color: _selectedDate == null ? areia.withOpacity(0.8) : Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Campo Palavra-passe
              TextField(
                controller: _passwordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: _buildInputDecoration('Palavra-passe', Icons.lock_outline),
              ),
              const SizedBox(height: 32),

              // Botão Criar Conta
              ElevatedButton(
                onPressed: _isLoading ? null : _criarConta,
                style: ElevatedButton.styleFrom(
                  backgroundColor: areia,
                  foregroundColor: azulEscuro,
                  disabledBackgroundColor: areia.withOpacity(0.5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24, width: 24,
                        child: CircularProgressIndicator(color: Color(0xFF0A2540), strokeWidth: 3),
                      )
                    : const Text('Criar Conta', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Um pequeno método auxiliar para não repetirmos código no design dos TextFields
  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: areia.withOpacity(0.8)),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: areia.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: areia, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      prefixIcon: Icon(icon, color: areia),
    );
  }
}