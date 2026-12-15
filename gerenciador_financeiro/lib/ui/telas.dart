import 'dart:async';
import 'dart:io';

import '../models/movimentacao.dart';
import '../models/tipo_movimentacao.dart';
import '../services/gerenciador_financeiro.dart';
import '../utils/formatador.dart';
import '../utils/validador.dart';
import 'console.dart';
import 'cores.dart';

// -----------------------------------------------------------------------------
// Abertura, menu e encerramento
// -----------------------------------------------------------------------------

/// Mostra o nome do sistema e a mensagem de boas-vindas.
void exibirBoasVindas() {
  const largura = 54;
  final nomeEspacado = nomeDoSistema.toUpperCase().split('').join(' ');
  final borda = Cor.ciano('║');

  print('');
  print(Cor.ciano('╔${'═' * largura}╗'));
  print('$borda${_centralizar('', largura)}$borda');
  print('$borda${Cor.negrito(_centralizar(nomeEspacado, largura))}$borda');
  print('$borda${_centralizar('Meu Gerenciador Financeiro', largura)}$borda');
  print('$borda${_centralizar('', largura)}$borda');
  print(Cor.ciano('╚${'═' * largura}╝'));
  print('');
  print('Olá! Boas-vindas ao $nomeDoSistema.');
  print('Aqui você registra suas receitas e despesas, acompanha o');
  print('saldo e descobre para onde o seu dinheiro está indo.');
  print('');
}

/// Mostra o menu principal com um resumo rápido no topo.
void exibirMenuPrincipal(GerenciadorFinanceiro gerenciador) {
  imprimirTitulo('MENU PRINCIPAL');
  print(
    '  Movimentações: ${gerenciador.quantidade}'
    '   |   Saldo atual: ${_saldoColorido(gerenciador.saldo)}',
  );
  print('');
  print('  [1] Cadastrar receita ou despesa');
  print('  [2] Listar todas as movimentações');
  print('  [3] Filtrar por tipo ou categoria');
  print('  [4] Remover movimentação');
  print('  [5] Ver resumo financeiro');
  print('  [0] Sair');
  print('');
}

/// Mensagem final, exibida quando o usuário sai do sistema.
void exibirDespedida(GerenciadorFinanceiro gerenciador) {
  print('');
  print('Saldo final: ${_saldoColorido(gerenciador.saldo)}');
  print(Cor.ciano('Obrigado por usar o $nomeDoSistema. Até a próxima!'));
  print('');
}

// -----------------------------------------------------------------------------
// [1] Cadastrar
// -----------------------------------------------------------------------------

/// Pergunta tipo, descrição, valor e categoria e cadastra a movimentação.
void telaCadastrar(GerenciadorFinanceiro gerenciador) {
  imprimirTitulo('CADASTRAR MOVIMENTAÇÃO');
  print('  [1] Receita (dinheiro que entra)');
  print('  [2] Despesa (dinheiro que sai)');
  print('  [0] Voltar ao menu');
  final opcao = lerOpcao('Tipo: ', minimo: 0, maximo: 2);
  if (opcao == 0) return;

  final tipo = opcao == 1 ? TipoMovimentacao.receita : TipoMovimentacao.despesa;

  final descricao = lerAteSerValido(
    'Descrição: ',
    (texto) => validarTexto(texto, 'A descrição'),
  );
  final valor = lerAteSerValido('Valor em R\$ (ex.: 150,75): ', converterValor);
  final categoria = _escolherCategoria(gerenciador, tipo);

  final nova = gerenciador.cadastrar(
    descricao: descricao,
    valor: valor,
    tipo: tipo,
    categoria: categoria,
  );

  print('');
  imprimirSucesso(
    '${tipo.rotulo} #${nova.id} cadastrada: ${nova.descricao} | '
    '${formatarReais(nova.valor)} | ${nova.categoria}',
  );
}

/// Lista as categorias numeradas e permite criar uma nova.
String _escolherCategoria(
  GerenciadorFinanceiro gerenciador,
  TipoMovimentacao tipo,
) {
  final categorias = gerenciador.categoriasDisponiveis(tipo);
  final opcaoOutra = categorias.length + 1;

  print('Categoria:');
  for (var i = 0; i < categorias.length; i++) {
    print('  [${i + 1}] ${categorias[i]}');
  }
  print('  [$opcaoOutra] Outra (digitar o nome)');

  final escolha = lerOpcao('Escolha: ', minimo: 1, maximo: opcaoOutra);
  if (escolha == opcaoOutra) {
    return lerAteSerValido(
      'Nome da nova categoria: ',
      (texto) =>
          validarTexto(texto, 'A categoria', maximo: tamanhoMaximoCategoria),
    );
  }
  return categorias[escolha - 1];
}

// -----------------------------------------------------------------------------
// [2] Listar
// -----------------------------------------------------------------------------

void telaListar(GerenciadorFinanceiro gerenciador) {
  imprimirTitulo('TODAS AS MOVIMENTAÇÕES');
  _imprimirTabela(gerenciador.movimentacoes);
}

// -----------------------------------------------------------------------------
// [3] Filtrar
// -----------------------------------------------------------------------------

void telaFiltrar(GerenciadorFinanceiro gerenciador) {
  imprimirTitulo('FILTRAR MOVIMENTAÇÕES');
  if (gerenciador.estaVazio) {
    imprimirAviso('Ainda não há movimentações cadastradas para filtrar.');
    return;
  }

  print('  [1] Por tipo (receitas ou despesas)');
  print('  [2] Por categoria');
  print('  [0] Voltar ao menu');
  final opcao = lerOpcao('Filtrar por: ', minimo: 0, maximo: 2);

  if (opcao == 1) {
    _filtrarPorTipo(gerenciador);
  } else if (opcao == 2) {
    _filtrarPorCategoria(gerenciador);
  }
}

void _filtrarPorTipo(GerenciadorFinanceiro gerenciador) {
  print('');
  print('  [1] Receitas');
  print('  [2] Despesas');
  final escolha = lerOpcao('Tipo: ', minimo: 1, maximo: 2);
  final tipo = escolha == 1
      ? TipoMovimentacao.receita
      : TipoMovimentacao.despesa;

  print('');
  print(Cor.negrito('Filtro aplicado: ${tipo.rotuloPlural}'));
  _imprimirTabela(gerenciador.filtrarPorTipo(tipo));
}

void _filtrarPorCategoria(GerenciadorFinanceiro gerenciador) {
  final categorias = gerenciador.categoriasCadastradas;

  print('');
  for (var i = 0; i < categorias.length; i++) {
    print('  [${i + 1}] ${categorias[i]}');
  }
  final escolha = lerOpcao('Categoria: ', minimo: 1, maximo: categorias.length);
  final categoria = categorias[escolha - 1];

  print('');
  print(Cor.negrito('Filtro aplicado: categoria "$categoria"'));
  _imprimirTabela(gerenciador.filtrarPorCategoria(categoria));
}

// -----------------------------------------------------------------------------
// [4] Remover
// -----------------------------------------------------------------------------

void telaRemover(GerenciadorFinanceiro gerenciador) {
  imprimirTitulo('REMOVER MOVIMENTAÇÃO');
  if (gerenciador.estaVazio) {
    imprimirAviso('Não há movimentações para remover.');
    return;
  }

  _imprimirTabela(gerenciador.movimentacoes);
  print('');
  final id = lerAteSerValido(
    'ID da movimentação a remover (0 para voltar): ',
    converterId,
  );
  if (id == 0) return;

  // Se o ID não existir, buscarPorId lança MovimentacaoNaoEncontradaException,
  // que é tratada pelo try/catch do menu principal.
  final movimentacao = gerenciador.buscarPorId(id);

  final confirmou = perguntarSimNao(
    'Remover "${movimentacao.descricao}" '
    '(${formatarReais(movimentacao.valor)})?',
  );
  if (!confirmou) {
    imprimirAviso('Remoção cancelada. Nada foi alterado.');
    return;
  }

  final saldoAntes = gerenciador.saldo;
  gerenciador.removerPorId(id);

  print('');
  imprimirSucesso('Movimentação #$id removida. Totais atualizados:');
  print(
    '  Saldo: ${_saldoColorido(saldoAntes)} → '
    '${_saldoColorido(gerenciador.saldo)}',
  );
  print(
    '  Receitas: ${Cor.verde(formatarReais(gerenciador.totalReceitas))}'
    '   |   Despesas: ${Cor.vermelho(formatarReais(gerenciador.totalDespesas))}',
  );
}

// -----------------------------------------------------------------------------
// [5] Resumo financeiro (assíncrono)
// -----------------------------------------------------------------------------

Future<void> telaResumo(GerenciadorFinanceiro gerenciador) async {
  imprimirTitulo('RESUMO FINANCEIRO');

  final resumo = await _aguardarComAnimacao(
    'Carregando resumo financeiro',
    gerenciador.gerarResumo(),
  );

  print('');
  print(
    '  Total de receitas   '
    '${Cor.verde(formatarReais(resumo.totalReceitas).padLeft(16))}',
  );
  print(
    '  Total de despesas   '
    '${Cor.vermelho(formatarReais(resumo.totalDespesas).padLeft(16))}',
  );
  print('  ${'─' * 36}');
  print('  Saldo               ${_saldoColorido(resumo.saldo, largura: 16)}');

  print('');
  print(Cor.negrito('  Gastos por categoria'));
  if (resumo.gastosPorCategoria.isEmpty) {
    print('  Nenhuma despesa cadastrada até agora.');
  } else {
    for (final gasto in resumo.gastosPorCategoria.entries) {
      final percentual = gasto.value / resumo.totalDespesas * 100;
      final tamanhoDaBarra = (percentual / 5).round();
      final barra = '█' * (tamanhoDaBarra < 1 ? 1 : tamanhoDaBarra);
      print(
        '  ${_cortar(gasto.key, 14)}'
        '${formatarReais(gasto.value).padLeft(15)}'
        '${formatarPercentual(percentual).padLeft(8)}  '
        '${Cor.vermelho(barra)}',
      );
    }
  }

  print('');
  if (resumo.quantidadeMovimentacoes == 0) {
    imprimirAviso(
      'Cadastre receitas e despesas para ver o resumo ganhar vida!',
    );
  } else if (resumo.saldo < 0) {
    imprimirAviso(
      'Atenção: as despesas superaram as receitas em '
      '${formatarReais(-resumo.saldo)}.',
    );
  } else if (resumo.totalReceitas > 0) {
    final guardado = resumo.saldo / resumo.totalReceitas * 100;
    imprimirSucesso(
      'Você guardou ${formatarPercentual(guardado)} do que recebeu. '
      'Continue assim!',
    );
  }
}

/// Mostra [mensagem] com pontinhos animados enquanto a [tarefa] não termina.
Future<T> _aguardarComAnimacao<T>(String mensagem, Future<T> tarefa) async {
  stdout.write(Cor.amarelo(mensagem));
  final pontinhos = Timer.periodic(
    const Duration(milliseconds: 400),
    (_) => stdout.write(Cor.amarelo('.')),
  );

  try {
    return await tarefa;
  } finally {
    pontinhos.cancel();
    print('');
  }
}

// -----------------------------------------------------------------------------
// Funções auxiliares de exibição
// -----------------------------------------------------------------------------

/// Imprime as movimentações em formato de tabela, com totais no rodapé.
void _imprimirTabela(List<Movimentacao> lista) {
  if (lista.isEmpty) {
    imprimirAviso('Nenhuma movimentação encontrada.');
    return;
  }

  final cabecalho =
      '${'ID'.padLeft(4)}  ${'Data'.padRight(10)}  ${'Tipo'.padRight(7)}  '
      '${'Categoria'.padRight(14)}  ${'Descrição'.padRight(24)}  '
      '${'Valor'.padLeft(16)}';
  final linha = '─' * cabecalho.length;

  print(Cor.negrito(cabecalho));
  print(linha);

  var receitas = 0.0;
  var despesas = 0.0;
  for (final m in lista) {
    final sinal = m.ehReceita ? '+' : '-';
    final valor = '$sinal ${formatarReais(m.valor)}'.padLeft(16);
    print(
      '${m.id.toString().padLeft(4)}  ${formatarData(m.data)}  '
      '${m.tipo.rotulo.padRight(7)}  ${_cortar(m.categoria, 14)}  '
      '${_cortar(m.descricao, 24)}  '
      '${m.ehReceita ? Cor.verde(valor) : Cor.vermelho(valor)}',
    );

    if (m.ehReceita) {
      receitas += m.valor;
    } else {
      despesas += m.valor;
    }
  }

  print(linha);
  print(
    '${lista.length} movimentação(ões)'
    '   |   Receitas: ${Cor.verde(formatarReais(receitas))}'
    '   |   Despesas: ${Cor.vermelho(formatarReais(despesas))}',
  );
}

/// Saldo em verde quando positivo e em vermelho quando negativo.
String _saldoColorido(double saldo, {int largura = 0}) {
  final texto = formatarReais(saldo).padLeft(largura);
  return texto.contains('-') ? Cor.vermelho(texto) : Cor.verde(texto);
}

/// Ajusta o texto para ocupar exatamente [largura] caracteres.
String _cortar(String texto, int largura) => texto.length <= largura
    ? texto.padRight(largura)
    : '${texto.substring(0, largura - 3)}...';

/// Centraliza o texto dentro de uma área de [largura] caracteres.
String _centralizar(String texto, int largura) {
  final esquerda = (largura - texto.length) ~/ 2;
  return '${' ' * esquerda}$texto'.padRight(largura);
}
