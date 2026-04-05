import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'profile_repository.dart'; // O repositório que faz a comunicação com o Firebase

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileRepository _repository = ProfileRepository();
  final Color azulEscuro = const Color(0xFF0A2540);
  final Color areia = const Color(0xFFE6D5B8);

  final _nameController = TextEditingController();
  
  // Variáveis de Estado
  File? _imageFile; // A foto que acabou de ser escolhida da galeria
  bool _isLoading = false; // Controla o estado de carregamento
  User? _currentUser; // Dados do utilizador logado atualmente

  @override
  void initState() {
    super.initState();
    _carregarDadosAtuais();
  }

  // Preenche a tela com os dados que já existem no Firebase
  void _carregarDadosAtuais() {
    _currentUser = FirebaseAuth.instance.currentUser;
    if (_currentUser != null) {
      _nameController.text = _currentUser!.displayName ?? '';
    }
  }

  // Abre a galeria nativa do telemóvel (Versão com Alertas)
  Future<void> _escolherFoto() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);

      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      // Vai mostrar um alerta no ecrã se a galeria for bloqueada
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Erro na Galeria'),
          content: Text(e.toString()),
        ),
      );
    }
  }

  // Envia tudo para o Firebase (Versão com Alertas de Depuração)
  Future<void> _salvarPerfil() async {
    // 1. Verifica se o nome está vazio
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('O nome não pode estar vazio.')));
      return;
    }

    // 2. Verifica se o utilizador está realmente logado!
    if (FirebaseAuth.instance.currentUser == null) {
      showDialog(
        context: context,
        builder: (ctx) => const AlertDialog(
          title: Text('Atenção Engenheiro!'),
          content: Text('Não há nenhum utilizador logado no momento. O Firebase não deixa salvar fotos de fantasmas!'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _repository.updateProfile(
        name: _nameController.text.trim(),
        imageFile: _imageFile,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Perfil atualizado com sucesso!', style: TextStyle(color: Colors.white)), 
          backgroundColor: Colors.green
        ));
        setState(() {
          _carregarDadosAtuais();
          _imageFile = null;
        });
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Erro do Firebase'),
            content: Text(e.toString()),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Editar Perfil', style: TextStyle(color: areia)),
        backgroundColor: azulEscuro,
        iconTheme: IconThemeData(color: areia),
      ),
      // SafeArea garante que o conteúdo não fica por baixo do "notch" da câmara do telemóvel
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              
              // 1. O AVATAR COM A FOTO E O ÍCONE DE CÂMARA
              GestureDetector(
                onTap: _isLoading ? null : _escolherFoto, // Desativa o clique se estiver a salvar
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey[300],
                      // Lógica da Imagem: Se tem foto nova, mostra. Se não, mostra a da nuvem. Se não tem nenhuma, fica cinza.
                      backgroundImage: _imageFile != null 
                          ? FileImage(_imageFile!) as ImageProvider
                          : (_currentUser?.photoURL != null ? NetworkImage(_currentUser!.photoURL!) : null),
                      child: _imageFile == null && _currentUser?.photoURL == null
                          ? Icon(Icons.person, size: 60, color: Colors.grey[600])
                          : null,
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: azulEscuro,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Icon(Icons.camera_alt, color: areia, size: 20),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // 2. CAMPO DO NOME
              TextField(
                controller: _nameController,
                enabled: !_isLoading, // Bloqueia o teclado se estiver a salvar
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Seu Nome Profissional',
                  prefixIcon: Icon(Icons.badge, color: azulEscuro),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: azulEscuro, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // 3. BOTÃO DE SALVAR COM LOADING
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: azulEscuro,
                    foregroundColor: areia,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _isLoading ? null : _salvarPerfil,
                  child: _isLoading
                      ? SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: areia, strokeWidth: 3),
                        )
                      : const Text(
                          'SALVAR ALTERAÇÕES',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}