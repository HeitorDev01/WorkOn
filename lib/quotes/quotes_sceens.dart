import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:workon_dart/pdf_service.dart';
import '../clients/client_repository.dart';
// ============================================================================
// ESTRUTURA DE DADOS: O ITEM DO ORÇAMENTO
// ============================================================================
class ItemOrcamento {
  final String descricao;
  final int quantidade;
  final double precoUnitario;

  ItemOrcamento({
    required this.descricao,
    required this.quantidade,
    required this.precoUnitario,
  });

  double get total => quantidade * precoUnitario;
}

// ============================================================================
// 1. TELA PRINCIPAL: ESCOLHER CLIENTE
// ============================================================================
class QuotesScreen extends StatefulWidget {
  const QuotesScreen({super.key});

  @override
  State<QuotesScreen> createState() => _QuotesScreenState();
}

class _QuotesScreenState extends State<QuotesScreen> {
  final ClientRepository _clientRepository = ClientRepository();
  final Color azulEscuro = const Color(0xFF0A2540);
  final Color areia = const Color(0xFFE6D5B8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Novo Orçamento', style: TextStyle(color: areia)),
        backgroundColor: azulEscuro,
        iconTheme: IconThemeData(color: areia),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text('Selecione o Cliente:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: azulEscuro)),
          ),
          Expanded(
            child: StreamBuilder<List<ClientModel>>(
              stream: _clientRepository.getClients(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: azulEscuro));
                }
                final clientes = snapshot.data ?? [];
                if (clientes.isEmpty) {
                  return const Center(child: Text('Cadastre clientes primeiro.', style: TextStyle(color: Colors.grey)));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: clientes.length,
                  itemBuilder: (context, index) {
                    final cliente = clientes[index];
                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(backgroundColor: areia, child: Icon(Icons.person, color: azulEscuro)),
                        title: Text(cliente.name, style: TextStyle(fontWeight: FontWeight.bold, color: azulEscuro)),
                        subtitle: Text(cliente.company.isNotEmpty ? cliente.company : 'Cliente Individual'),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: azulEscuro),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => QuoteBuilderScreen(cliente: cliente)),
                          );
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
    );
  }
}

// ============================================================================
// 2. CONSTRUTOR DE ORÇAMENTOS (MÚLTIPLOS ITENS E EDIÇÃO)
// ============================================================================
class QuoteBuilderScreen extends StatefulWidget {
  final ClientModel cliente;
  const QuoteBuilderScreen({super.key, required this.cliente});

  @override
  State<QuoteBuilderScreen> createState() => _QuoteBuilderScreenState();
}

class _QuoteBuilderScreenState extends State<QuoteBuilderScreen> {
  final Color azulEscuro = const Color(0xFF0A2540);
  final Color areia = const Color(0xFFE6D5B8);

  final List<ItemOrcamento> _itens = [];
  
  // NOVO: Memória de qual item estamos a editar
  int? _indexEmEdicao;
  
  final _descricaoController = TextEditingController();
  final _qtdController = TextEditingController(text: '1');
  final _precoController = TextEditingController();

  double get _valorTotalGeral {
    return _itens.fold(0, (soma, item) => soma + item.total);
  }

  // NOVO: Função que serve tanto para Adicionar como para Atualizar
  void _adicionarOuAtualizarItem() {
    if (_descricaoController.text.trim().isEmpty || _precoController.text.trim().isEmpty) return;

    final qtd = int.tryParse(_qtdController.text) ?? 1;
    final precoTexto = _precoController.text.replaceAll(',', '.');
    final preco = double.tryParse(precoTexto) ?? 0.0;

    final novoItem = ItemOrcamento(
      descricao: _descricaoController.text.trim(),
      quantidade: qtd,
      precoUnitario: preco,
    );

    setState(() {
      if (_indexEmEdicao != null) {
        // Se estamos a editar, substitui o item na posição correta
        _itens[_indexEmEdicao!] = novoItem;
        _indexEmEdicao = null; // Limpa a memória de edição
      } else {
        // Se não estamos a editar, adiciona um novo ao final da lista
        _itens.add(novoItem);
      }
    });

    // Limpa os campos após guardar
    _descricaoController.clear();
    _qtdController.text = '1';
    _precoController.clear();
    
    FocusScope.of(context).unfocus();
  }

  // NOVO: Função que puxa os dados do item para as caixas de texto
  void _iniciarEdicao(int index) {
    setState(() {
      _indexEmEdicao = index;
      final item = _itens[index];
      
      _descricaoController.text = item.descricao;
      _qtdController.text = item.quantidade.toString();
      // Formata o preço de volta com a vírgula para ficar bonito
      _precoController.text = item.precoUnitario.toStringAsFixed(2).replaceAll('.', ',');
    });
  }

  // NOVO: Função para cancelar a edição a meio
  void _cancelarEdicao() {
    setState(() {
      _indexEmEdicao = null;
      _descricaoController.clear();
      _qtdController.text = '1';
      _precoController.clear();
    });
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final bool modoEdicao = _indexEmEdicao != null;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Construir Orçamento', style: TextStyle(color: areia, fontSize: 18)),
        backgroundColor: azulEscuro,
        iconTheme: IconThemeData(color: areia),
      ),
      body: Column(
        children: [
          // FORMULÁRIO DE ADIÇÃO / EDIÇÃO
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _descricaoController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Descrição do Serviço / Produto'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: _qtdController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Qtd'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _precoController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Preço Unitário (Ex: 150,00)', prefixText: 'R\$ '),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // BOTÕES DINÂMICOS
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _adicionarOuAtualizarItem,
                        icon: Icon(modoEdicao ? Icons.check : Icons.add_circle_outline, color: modoEdicao ? Colors.green : azulEscuro),
                        label: Text(modoEdicao ? 'Atualizar Item' : 'Adicionar à Lista', style: TextStyle(color: modoEdicao ? Colors.green : azulEscuro, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 45),
                          side: BorderSide(color: modoEdicao ? Colors.green : azulEscuro, width: modoEdicao ? 2 : 1),
                        ),
                      ),
                    ),
                    if (modoEdicao) ...[
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: _cancelarEdicao,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(45, 45),
                          side: const BorderSide(color: Colors.redAccent),
                        ),
                        child: const Icon(Icons.close, color: Colors.redAccent),
                      ),
                    ]
                  ],
                ),
              ],
            ),
          ),

          // LISTA DE ITENS ADICIONADOS
          Expanded(
            child: _itens.isEmpty
                ? const Center(child: Text('Nenhum item adicionado ainda.\nPreencha os campos acima.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    itemCount: _itens.length,
                    itemBuilder: (context, index) {
                      final item = _itens[index];
                      // Destaca o item na lista se ele estiver a ser editado
                      final bool sendoEditado = _indexEmEdicao == index;

                      return Container(
                        color: sendoEditado ? Colors.amber.withOpacity(0.1) : Colors.transparent,
                        child: ListTile(
                          title: Text(item.descricao, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${item.quantidade}x R\$ ${item.precoUnitario.toStringAsFixed(2).replaceAll('.', ',')}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('R\$ ${item.total.toStringAsFixed(2).replaceAll('.', ',')}', style: TextStyle(color: azulEscuro, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 8),
                              
                              // NOVO BOTÃO DE EDITAR
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
                                onPressed: () => _iniciarEdicao(index),
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.zero,
                              ),
                              const SizedBox(width: 12),
                              
                              // BOTÃO DE APAGAR (Desativado se estiver a ser editado)
                              IconButton(
                                icon: Icon(Icons.delete_outline, color: sendoEditado ? Colors.grey : Colors.redAccent, size: 20),
                                onPressed: sendoEditado ? null : () {
                                  setState(() => _itens.removeAt(index));
                                },
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.zero,
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // RODAPÉ: VALOR TOTAL E GERAR PDF
         Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
            ),
            child: SafeArea(
              child: Column(
                // mainAxisSize: MainAxisSize.min garante que a coluna não ocupe mais espaço do que precisa
                mainAxisSize: MainAxisSize.min, 
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total do Orçamento:', style: TextStyle(fontSize: 16, color: Colors.grey)),
                      Text(
                        'R\$ ${_valorTotalGeral.toStringAsFixed(2).replaceAll('.', ',')}',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: azulEscuro),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // BOTÃO 1: PRÉ-VISUALIZAR O PDF (O seu código original)
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: azulEscuro,
                      side: BorderSide(color: azulEscuro, width: 2),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _itens.isEmpty || modoEdicao ? null : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PdfViewerScreen(
                            cliente: widget.cliente,
                            itens: _itens,
                            valorTotalGeral: _valorTotalGeral,
                          ),
                        ),
                      );
                    },
                    child: const Text('PRÉ-VISUALIZAR PDF', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                  
                  const SizedBox(height: 10), // Espacinho entre os botões
                  
                  // BOTÃO 2: GERAR E ENVIAR DIRETO PARA O WHATSAPP (A Nova Magia!)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600, // Verde WhatsApp
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.share, size: 20),
                    label: const Text('ENVIAR PELO WHATSAPP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    onPressed: _itens.isEmpty || modoEdicao ? null : () async {
                      try {
                        // 1. Transforma a lista de itens num texto para o PDF ler
                        // NOTA: Ajuste "item.nome" para o nome correto da variável que guarda o título do seu item (ex: item.titulo, item.descricao)
                        String descricaoFormatada = _itens.map((item) => '- ${item.descricao}').join('\n');

                        // 2. Chama a nossa fábrica de PDFs
                        await PdfService.gerarECompartilharOrcamento(
                          nomeCliente: widget.cliente.name, // Ajuste para a variável que tem o nome do cliente
                          descricaoServicos: descricaoFormatada,
                          valorTotal: _valorTotalGeral.toStringAsFixed(2).replaceAll('.', ','),
                        );
                      } catch (e) {
                        // Se algo der errado, avisa na tela
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Erro ao partilhar: $e'), backgroundColor: Colors.redAccent),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

// ============================================================================
// 3. TELA DO LEITOR DE PDF (MANTÉM-SE EXATAMENTE IGUAL)
// ============================================================================
class PdfViewerScreen extends StatelessWidget {
  final ClientModel cliente;
  final List<ItemOrcamento> itens;
  final double valorTotalGeral;

  const PdfViewerScreen({
    super.key,
    required this.cliente,
    required this.itens,
    required this.valorTotalGeral,
  });

  Future<Uint8List> _gerarOrcamentoPdf(PdfPageFormat format) async {
    final pdf = pw.Document();
    
    final hoje = DateTime.now();
    final dataFormatada = '${hoje.day.toString().padLeft(2, '0')}/${hoje.month.toString().padLeft(2, '0')}/${hoje.year}';

    pdf.addPage(
      pw.Page(
        pageFormat: format,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('O MEU NEGÓCIO', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColor.fromInt(0xFF0A2540))),
                  pw.Text('ORÇAMENTO', style: pw.TextStyle(fontSize: 16, color: PdfColors.grey700)),
                ]
              ),
              pw.SizedBox(height: 20),
              pw.Divider(color: PdfColors.grey400),
              pw.SizedBox(height: 20),

              pw.Text('DADOS DO CLIENTE', style: pw.TextStyle(fontSize: 12, color: PdfColors.grey600)),
              pw.SizedBox(height: 8),
              pw.Text('Nome: ${cliente.name}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              if (cliente.company.isNotEmpty) pw.Text('Empresa: ${cliente.company}'),
              if (cliente.phone.isNotEmpty) pw.Text('Contacto: ${cliente.phone}'),
              pw.SizedBox(height: 8),
              pw.Text('Data de Emissão: $dataFormatada', style: pw.TextStyle(color: PdfColors.grey700)),
              pw.SizedBox(height: 30),

              pw.TableHelper.fromTextArray(
                context: context,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF0A2540)),
                cellAlignment: pw.Alignment.centerLeft,
                data: <List<String>>[
                  ['Descrição do Serviço / Produto', 'Qtd', 'Preço Unit.', 'Total'],
                  ...itens.map((item) => [
                        item.descricao,
                        item.quantidade.toString(),
                        'R\$ ${item.precoUnitario.toStringAsFixed(2).replaceAll('.', ',')}',
                        'R\$ ${item.total.toStringAsFixed(2).replaceAll('.', ',')}',
                      ]),
                ],
              ),
              pw.SizedBox(height: 20),

              pw.Container(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'TOTAL: R\$ ${valorTotalGeral.toStringAsFixed(2).replaceAll('.', ',')}', 
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColor.fromInt(0xFF0A2540))
                ),
              ),
              pw.Spacer(),

              pw.Divider(color: PdfColors.grey400),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text(
                  'Este orçamento é válido por 15 dias. Obrigado pela preferência!',
                  style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic, color: PdfColors.grey600)
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  @override
  Widget build(BuildContext context) {
    const Color azulEscuro = Color(0xFF0A2540);
    const Color areia = Color(0xFFE6D5B8);

    return Scaffold(
      appBar: AppBar(
        title: Text('PDF Gerado', style: TextStyle(color: areia)),
        backgroundColor: azulEscuro,
        iconTheme: IconThemeData(color: areia),
      ),
      body: PdfPreview(
        build: (format) => _gerarOrcamentoPdf(format),
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        pdfFileName: 'Orcamento_${cliente.name.replaceAll(' ', '_')}.pdf',
        scrollViewDecoration: BoxDecoration(color: Colors.grey[200]),
      ),
    );
  }
}