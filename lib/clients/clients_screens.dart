import 'package:flutter/material.dart';
import 'package:workon_dart/communication_service.dart';
import 'client_repository.dart';
class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final ClientRepository _clientRepository = ClientRepository();
  final TextEditingController _searchController = TextEditingController();
  
  String _searchQuery = '';

  final Color azulEscuro = const Color(0xFF0A2540);
  final Color areia = const Color(0xFFE6D5B8);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------------
  // PAINEL DE CADASTRO RÁPIDO DE CLIENTE
  // ------------------------------------------------------------------------
  void _abrirFormularioCliente({ClientModel? clienteExistente}) {
    final nomeController = TextEditingController(text: clienteExistente?.name ?? '');
    final empresaController = TextEditingController(text: clienteExistente?.company ?? '');
    final telefoneController = TextEditingController(text: clienteExistente?.phone ?? '');
    final dataNascController = TextEditingController(text: clienteExistente?.dateOfBirth ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          // O Padding do bottomInsets faz o formulário subir quando o teclado aparece
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24, right: 24, top: 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  clienteExistente == null ? 'Novo Cliente' : 'Editar Cliente',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: azulEscuro),
                ),
                const SizedBox(height: 16),
                
                // Campo Nome (Obrigatório)
                TextField(
                  controller: nomeController,
                  textCapitalization: TextCapitalization.words,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'Nome Completo *',
                    prefixIcon: Icon(Icons.person_outline, color: azulEscuro),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Campo Empresa (Opcional)
                TextField(
                  controller: empresaController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Empresa / Negócio (Opcional)',
                    prefixIcon: Icon(Icons.business, color: azulEscuro),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),

                // Campo Telefone (Opcional)
                TextField(
                  controller: telefoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'WhatsApp / Telefone (Opcional)',
                    prefixIcon: Icon(Icons.phone, color: azulEscuro),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),

                // Campo Data de Nascimento (Opcional) - Texto simples para ser rápido
                TextField(
                  controller: dataNascController,
                  keyboardType: TextInputType.datetime,
                  decoration: InputDecoration(
                    labelText: 'Data de Nascimento (Ex: 25/04/1990)',
                    prefixIcon: Icon(Icons.cake_outlined, color: azulEscuro),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Botão Guardar
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: azulEscuro,
                      foregroundColor: areia,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    
                    onPressed: () async {
                      if (nomeController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('O Nome do cliente é obrigatório!'), backgroundColor: Colors.redAccent),
                        );
                        return;
                      }

                      final fecharPainel = Navigator.of(context);

                      final novoCliente = ClientModel(
                        id: clienteExistente?.id ?? '',
                        name: nomeController.text.trim(),
                        company: empresaController.text.trim(),
                        phone: telefoneController.text.trim(),
                        dateOfBirth: dataNascController.text.trim(),
                        servicosPrestados: clienteExistente?.servicosPrestados ?? 0,
                      );

                      if (clienteExistente == null) {
                        await _clientRepository.addClient(novoCliente);
                      } else {
                        await _clientRepository.updateClient(novoCliente);
                      }
                      
                      fecharPainel.pop();
                    },
                    child: Text(
                      clienteExistente == null ? 'Cadastrar Cliente' : 'Guardar Alterações', 
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Gestão de Clientes', style: TextStyle(color: areia)),
        backgroundColor: azulEscuro,
        iconTheme: IconThemeData(color: areia),
      ),
      body: Column(
        children: [
          // BARRA DE PESQUISA
          Container(
            color: azulEscuro,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Pesquisar por nome ou empresa...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          
          // LISTA DE CLIENTES
          Expanded(
            child: StreamBuilder<List<ClientModel>>(
              stream: _clientRepository.getClients(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: azulEscuro));
                }
                if (snapshot.hasError) {
                  return const Center(child: Text('Erro ao carregar clientes.', style: TextStyle(color: Colors.red)));
                }

                final todosClientes = snapshot.data ?? [];
                
                // Filtro da Barra de Pesquisa
                final clientesFiltrados = todosClientes.where((cliente) {
                  final nomeMatches = cliente.name.toLowerCase().contains(_searchQuery);
                  final empresaMatches = cliente.company.toLowerCase().contains(_searchQuery);
                  return nomeMatches || empresaMatches;
                }).toList();

                if (clientesFiltrados.isEmpty) {
                  return const Center(
                    child: Text('Nenhum cliente encontrado.\nClique no + para adicionar.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16).copyWith(bottom: 80),
                  itemCount: clientesFiltrados.length,
                  itemBuilder: (context, index) {
                    final cliente = clientesFiltrados[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 1,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: areia,
                          child: Text(
                            cliente.name[0].toUpperCase(), // Primeira letra do nome
                            style: TextStyle(color: azulEscuro, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(cliente.name, style: TextStyle(fontWeight: FontWeight.bold, color: azulEscuro)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (cliente.company.isNotEmpty) 
                              Text(cliente.company, style: const TextStyle(color: Colors.grey)),
                            if (cliente.phone.isNotEmpty) 
                              Text(cliente.phone, style: TextStyle(color: azulEscuro.withOpacity(0.6), fontSize: 12)),
                          ],
                        ),
                        // NOVO TRAILING COM BOTÃO DE WHATSAPP
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min, // Impede que o Row ocupe a tela toda e quebre o layout
                          children: [
                            // Só mostra o botão se o cliente tiver um telefone cadastrado
                            if (cliente.phone.isNotEmpty)
                              IconButton(
                                icon: const Icon(Icons.chat_outlined, color: Colors.green, size: 28),
                                tooltip: 'Chamar no WhatsApp',
                                onPressed: () async {
                                  try {
                                    // AQUI ACONTECE A MÁGICA!
                                    await CommunicationService.abrirWhatsApp(
                                      telefone: cliente.phone,
                                      mensagem: 'Olá ${cliente.name}, tudo bem? Aqui é do app WorkOn!',
                                    );
                                  } catch (e) {
                                    // Se der erro (ex: celular sem WhatsApp instalado), avisa o usuário
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(e.toString()), backgroundColor: Colors.redAccent),
                                    );
                                  }
                                },
                              ),
                            const SizedBox(width: 8), // Espacinho entre o botão e o número
                            
                            // A SUA COLUNA ANTIGA CONTINUA AQUI INTACTA
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${cliente.servicosPrestados}',
                                  style: TextStyle(color: azulEscuro, fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                                const Text('Serviços', style: TextStyle(color: Colors.grey, fontSize: 10)),
                              ],
                            ),
                          ],
                        ),
                        onTap: () {
                          // Aqui no futuro vamos abrir o perfil detalhado do cliente (Ver serviços, histórico, etc)
                          _abrirFormularioCliente(clienteExistente: cliente); 
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: areia,
        foregroundColor: azulEscuro,
        onPressed: () => _abrirFormularioCliente(),
        icon: const Icon(Icons.person_add),
        label: const Text('Novo Cliente'),
      ),
    );
  }

}