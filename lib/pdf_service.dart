import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class PdfService {
  static Future<void> gerarECompartilharOrcamento({
    required String nomeCliente,
    required String descricaoServicos,
    required String valorTotal,
  }) async {
    // 1. Inicia o documento em branco
    final pdf = pw.Document();

    // 2. Desenha a página (Padrão A4)
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Cabeçalho Profissional
              pw.Text('WorkOn - Orçamento Profissional', 
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
              pw.SizedBox(height: 30),
              
              // Dados do Cliente
              pw.Text('Cliente: $nomeCliente', style: const pw.TextStyle(fontSize: 18)),
              pw.SizedBox(height: 20),
              
              // Serviços
              pw.Text('Serviços e Materiais:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Text(descricaoServicos, style: const pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 30),
              
              pw.Divider(color: PdfColors.grey),
              pw.SizedBox(height: 10),
              
              // Valor Final
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text('Valor Total: ', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                  pw.Text('R\$ $valorTotal', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.green700)),
                ]
              )
            ],
          );
        },
      ),
    );

    // 3. Salva o PDF numa pasta temporária do tablet
    final diretorio = await getTemporaryDirectory();
    final arquivo = File('${diretorio.path}/Orcamento_${nomeCliente.replaceAll(' ', '_')}.pdf');
    await arquivo.writeAsBytes(await pdf.save());

    // 4. Chama o "Estafeta" (Abre a gaveta do Android com o WhatsApp, Email, etc.)
    await Share.shareXFiles(
      [XFile(arquivo.path)],
      text: 'Olá $nomeCliente! Segue em anexo o nosso orçamento atualizado. Qualquer dúvida, estou à disposição!',
    );
  }
}
