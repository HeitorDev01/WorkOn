class CustomAuthException implements Exception {
  final String message;
  
  CustomAuthException(this.message);

  factory CustomAuthException.fromFirebase(String code) {
    switch (code) {
      case 'user-not-found':
        return CustomAuthException('Não foi encontrado nenhum utilizador com este e-mail.');
      case 'wrong-password':
        return CustomAuthException('A palavra-passe está incorreta.');
      case 'email-already-in-use':
        return CustomAuthException('Este e-mail já está registado na plataforma.');
      case 'weak-password':
        return CustomAuthException('A palavra-passe é demasiado fraca. Use pelo menos 6 caracteres.');
      case 'invalid-email':
        return CustomAuthException('O formato do e-mail é inválido.');
      case 'network-request-failed':
        return CustomAuthException('Sem ligação à internet. Verifique a sua rede.');
      default:
        return CustomAuthException('Ocorreu um erro inesperado. Tente novamente mais tarde.');
    }
  }

  @override
  String toString() => message;
}