import 'package:flutter/material.dart';
import 'package:workon_dart/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:workon_dart/features/auth/domain/repositories/auth_repository.dart';
import 'package:workon_dart/features/auth/presentation/signup_screen.dart';
// IMPORTANTE: Ajuste estes caminhos de acordo com a sua estrutura de pastas!
// Importe o ficheiro onde guardámos a classe AuthRepositoryImpl

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // 1. Instanciamos o nosso repositório que fala com o Firebase
  final AuthRepository _authRepository = AuthRepositoryImpl();
  
  // 2. Variável para controlar se estamos a carregar (mostra o spinner)
  bool _isLoading = false;

  final Color azulEscuro = const Color(0xFF0A2540); 
  final Color areia = const Color(0xFFE6D5B8);      

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // 3. A função principal que faz o login acontecer!
  Future<void> _fazerLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // Validação simples
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, preencha o e-mail e a palavra-passe.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Atualiza a tela para mostrar o "A carregar..."
    setState(() {
      _isLoading = true;
    });

    try {
      // Chama o Firebase através do nosso repositório
      final user = await _authRepository.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (user != null && mounted) {
        // Sucesso!
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bem-vindo ao WorkOn! Login com sucesso.'),
            backgroundColor: Colors.green,
          ),
        );
        // AQUI: No futuro, navegaremos para a Home do App.
      }
    } catch (e) {
      // Se der erro (ex: senha errada, utilizador não existe), mostramos o erro
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      // Tira o "A carregar..." independentemente de dar certo ou errado
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: azulEscuro,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.work_outline, size: 80, color: areia),
              const SizedBox(height: 16),
              Text(
                'WorkOn',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: areia,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 48),

              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'E-mail',
                  labelStyle: TextStyle(color: areia.withOpacity(0.8)),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: areia.withOpacity(0.4)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: areia, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.email_outlined, color: areia),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _passwordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Palavra-passe',
                  labelStyle: TextStyle(color: areia.withOpacity(0.8)),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: areia.withOpacity(0.4)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: areia, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.lock_outline, color: areia),
                ),
              ),
              const SizedBox(height: 32),

              // Botão de Entrar Atualizado
              ElevatedButton(
                // 4. Se estiver a carregar, desativa o botão (null)
                onPressed: _isLoading ? null : _fazerLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: areia,
                  foregroundColor: azulEscuro,
                  disabledBackgroundColor: areia.withOpacity(0.5), // Cor quando está desativado
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: Color(0xFF0A2540),
                          strokeWidth: 3,
                        ),
                      )
                    : const Text(
                        'Entrar',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(child: Divider(color: areia.withOpacity(0.3))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('OU', style: TextStyle(color: areia.withOpacity(0.7))),
                  ),
                  Expanded(child: Divider(color: areia.withOpacity(0.3))),
                ],
              ),
              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Login com Google em construção...')),
                  );
                },
                icon: Icon(Icons.g_mobiledata, size: 32, color: areia),
                label: Text(
                  'Continuar com o Google',
                  style: TextStyle(color: areia, fontSize: 16),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: BorderSide(color: areia.withOpacity(0.5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                
              ),
              const SizedBox(height: 24),
              // Botão "Não tem conta? Registe-se"
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Não tem uma conta?',
                    style: TextStyle(color: areia.withOpacity(0.8)),
                  ),
                  TextButton(
                    onPressed: () {
                      // Navega para a tela de Registo!
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SignUpScreen()),
                      );
                    },
                    child: Text(
                      'Criar Conta',
                      style: TextStyle(
                        color: areia,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}