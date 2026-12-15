/// Lançada quando um dado informado não passa nas regras de validação.
class ValidacaoException implements Exception {
  final String mensagem;

  ValidacaoException(this.mensagem);

  @override
  String toString() => mensagem;
}

/// Lançada quando não existe movimentação com o identificador procurado.
class MovimentacaoNaoEncontradaException implements Exception {
  final int id;

  MovimentacaoNaoEncontradaException(this.id);

  String get mensagem =>
      'Não existe movimentação com o ID $id. Veja os IDs na opção 2.';

  @override
  String toString() => mensagem;
}

/// Lançada quando o teclado deixa de enviar dados (ex.: Ctrl+Z no Windows
/// ou Ctrl+D no Linux), para o programa poder encerrar com calma.
class EntradaEncerradaException implements Exception {
  @override
  String toString() => 'A entrada de dados foi encerrada.';
}
