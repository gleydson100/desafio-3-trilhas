import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';

/// Ponto de entrada do Cofrinho.
///
/// Mostra o menu, lê a opção digitada e executa a tela correspondente até que
/// o usuário escolha sair. Qualquer erro é tratado sem encerrar o programa.
Future<void> main() async {
  final gerenciador = GerenciadorFinanceiro();

  exibirBoasVindas();

  try {
    if (perguntarSimNao('Deseja carregar dados fictícios para testar?')) {
      carregarDadosDeExemplo(gerenciador);
      imprimirSucesso(
        '${gerenciador.quantidade} movimentações de exemplo carregadas.',
      );
    }

    var executando = true;
    while (executando) {
      exibirMenuPrincipal(gerenciador);
      final entrada = lerTexto('Escolha uma opção: ');

      try {
        final opcao = int.parse(entrada);

        switch (opcao) {
          case 1:
            telaCadastrar(gerenciador);
          case 2:
            telaListar(gerenciador);
          case 3:
            telaFiltrar(gerenciador);
          case 4:
            telaRemover(gerenciador);
          case 5:
            await telaResumo(gerenciador);
          case 0:
            executando = !perguntarSimNao(
              'Deseja mesmo sair? Os dados cadastrados serão perdidos',
            );
            continue; // volta direto para o menu (ou encerra), sem pausa
          default:
            imprimirErro(
              'A opção $opcao não existe. Escolha um número de 0 a 5.',
            );
        }
      } on FormatException {
        imprimirErro(
          entrada.isEmpty
              ? 'Nenhuma opção digitada. Escolha um número de 0 a 5.'
              : '"$entrada" não é uma opção válida. Digite apenas o número.',
        );
      } on ValidacaoException catch (erro) {
        imprimirErro(erro.mensagem);
      } on MovimentacaoNaoEncontradaException catch (erro) {
        imprimirErro(erro.mensagem);
      } on EntradaEncerradaException {
        rethrow; // tratada no try/catch de fora, que encerra o programa
      } catch (erro) {
        imprimirErro('Algo inesperado aconteceu: $erro');
        imprimirAviso('Não se preocupe, o sistema continua funcionando.');
      }

      aguardarEnter();
    }
  } on EntradaEncerradaException {
    print('');
    imprimirAviso('A entrada de dados foi encerrada.');
  }

  exibirDespedida(gerenciador);
}
