import 'package:url_launcher/url_launcher.dart';

class CommunicationService {
  
  // ---------------------------------------------------------
  // MENSAGEM PARA O WHATSAPP
  // ---------------------------------------------------------
  static Future<void> abrirWhatsApp({required String telefone, required String mensagem}) async {
    // Limpa o número para garantir que só passam números (remove traços, espaços, etc.)
    String numeroLimpo = telefone.replaceAll(RegExp(r'[^0-9]'), '');
    
    // Se for um número de Portugal (exemplo), precisa do indicativo. 
    // Adapte o "55" para o DDI do seu país se for Brasil, ou "351" para Portugal.
    if (!numeroLimpo.startsWith('55')) {
      numeroLimpo = '55$numeroLimpo'; 
    }

    // Cria o link oficial do WhatsApp
    final url = Uri.parse('https://wa.me/$numeroLimpo?text=${Uri.encodeComponent(mensagem)}');

    // Tenta abrir o aplicativo do WhatsApp no telemóvel
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      throw 'Não foi possível abrir o WhatsApp.';
    }
  }

  // ---------------------------------------------------------
  // MENSAGEM PARA O E-MAIL
  // ---------------------------------------------------------
  static Future<void> abrirEmail({required String emailPara, required String assunto, required String corpo}) async {
    final url = Uri.parse('mailto:$emailPara?subject=${Uri.encodeComponent(assunto)}&body=${Uri.encodeComponent(corpo)}');

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Não foi possível abrir o aplicativo de E-mail.';
    }
  }
}