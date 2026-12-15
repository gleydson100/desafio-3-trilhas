import '../data/categorias.dart';
import '../exceptions/excecoes.dart';
import '../models/movimentacao.dart';
import '../models/resumo_financeiro.dart';
import '../models/tipo_movimentacao.dart';
import '../utils/validador.dart';

/// Concentra as regras financeiras: cadastro, consulta, filtros, remoção e
/// cálculo dos totais. As movimentações ficam apenas na memória.
class GerenciadorFinanceiro {
  GerenciadorFinanceiro({
    this.tempoDeCarregamento = const Duration(seconds: 2),
  });

  /// Tempo de espera usado para simular o carregamento do resumo.
  final Duration tempoDeCarregamento;

  /// Lista com todas as movimentações cadastradas.
  final List<Movimentacao> _movimentacoes = [];

  /// Próximo ID a ser usado. Nunca é reaproveitado, mesmo após remoções.
  int _proximoId = 1;

  /// Cópia somente leitura das movimentações, na ordem de cadastro.
  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  int get quantidade => _movimentacoes.length;

  bool get estaVazio => _movimentacoes.isEmpty;

  // ---------------------------------------------------------------------------
  // Cadastro
  // ---------------------------------------------------------------------------

  /// Valida os dados, gera um ID único e guarda a nova movimentação.
  ///
  /// Lança [ValidacaoException] se algum dado for inválido.
  Movimentacao cadastrar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
    DateTime? data,
  }) {
    final movimentacao = Movimentacao(
      id: _proximoId,
      descricao: validarTexto(descricao, 'A descrição'),
      valor: validarValor(valor),
      tipo: tipo,
      categoria: _padronizarCategoria(
        validarTexto(categoria, 'A categoria', maximo: tamanhoMaximoCategoria),
      ),
      data: data,
    );

    _movimentacoes.add(movimentacao);
    _proximoId++;
    return movimentacao;
  }

  // ---------------------------------------------------------------------------
  // Consultas e filtros
  // ---------------------------------------------------------------------------

  /// Procura uma movimentação pelo ID.
  ///
  /// Lança [MovimentacaoNaoEncontradaException] se o ID não existir.
  Movimentacao buscarPorId(int id) {
    for (final movimentacao in _movimentacoes) {
      if (movimentacao.id == id) return movimentacao;
    }
    throw MovimentacaoNaoEncontradaException(id);
  }

  /// Apenas as receitas ou apenas as despesas.
  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) =>
      _movimentacoes.where((m) => m.tipo == tipo).toList();

  /// Apenas as movimentações de uma categoria (sem diferenciar maiúsculas).
  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final procurada = categoria.trim().toLowerCase();
    return _movimentacoes
        .where((m) => m.categoria.toLowerCase() == procurada)
        .toList();
  }

  /// Categorias que já possuem movimentações, em ordem alfabética.
  List<String> get categoriasCadastradas {
    final categorias = _movimentacoes.map((m) => m.categoria).toSet().toList();
    categorias.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return categorias;
  }

  /// Categorias sugeridas para o [tipo] mais as que o usuário já criou.
  List<String> categoriasDisponiveis(TipoMovimentacao tipo) {
    final categorias = [...categoriasSugeridas(tipo)];
    for (final movimentacao in _movimentacoes) {
      if (movimentacao.tipo == tipo &&
          !categorias.contains(movimentacao.categoria)) {
        categorias.add(movimentacao.categoria);
      }
    }
    return categorias;
  }

  // ---------------------------------------------------------------------------
  // Remoção
  // ---------------------------------------------------------------------------

  /// Remove a movimentação com o [id] informado e a devolve.
  ///
  /// Lança [MovimentacaoNaoEncontradaException] se o ID não existir.
  Movimentacao removerPorId(int id) {
    final movimentacao = buscarPorId(id);
    _movimentacoes.remove(movimentacao);
    return movimentacao;
  }

  // ---------------------------------------------------------------------------
  // Cálculos
  // ---------------------------------------------------------------------------

  double get totalReceitas => _somarPorTipo(TipoMovimentacao.receita);

  double get totalDespesas => _somarPorTipo(TipoMovimentacao.despesa);

  /// Receitas menos despesas. Pode ser negativo.
  double get saldo => totalReceitas - totalDespesas;

  /// Agrupa as despesas por categoria em um [Map], do maior gasto ao menor.
  Map<String, double> gastosPorCategoria() {
    final gastos = <String, double>{};

    for (final movimentacao in _movimentacoes) {
      if (movimentacao.ehDespesa) {
        gastos.update(
          movimentacao.categoria,
          (totalAtual) => totalAtual + movimentacao.valor,
          ifAbsent: () => movimentacao.valor,
        );
      }
    }

    final ordenados = gastos.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(ordenados);
  }

  /// Monta o resumo financeiro de forma assíncrona.
  ///
  /// O [Future.delayed] simula um carregamento demorado, como se os dados
  /// viessem de um servidor.
  Future<ResumoFinanceiro> gerarResumo() async {
    await Future.delayed(tempoDeCarregamento);

    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      saldo: saldo,
      gastosPorCategoria: gastosPorCategoria(),
      quantidadeMovimentacoes: quantidade,
    );
  }

  // ---------------------------------------------------------------------------
  // Funções auxiliares
  // ---------------------------------------------------------------------------

  double _somarPorTipo(TipoMovimentacao tipo) {
    var total = 0.0;
    for (final movimentacao in _movimentacoes) {
      if (movimentacao.tipo == tipo) {
        total += movimentacao.valor;
      }
    }
    return total;
  }

  /// Faz "alimentação", "ALIMENTAÇÃO" e "Alimentação" virarem a mesma
  /// categoria, para que o agrupamento do resumo fique correto.
  String _padronizarCategoria(String nome) {
    final conhecidas = [
      ...categoriasDeReceita,
      ...categoriasDeDespesa,
      ..._movimentacoes.map((m) => m.categoria),
    ];

    for (final conhecida in conhecidas) {
      if (conhecida.toLowerCase() == nome.toLowerCase()) return conhecida;
    }

    // Categoria nova: só deixa a primeira letra maiúscula.
    return '${nome[0].toUpperCase()}${nome.substring(1)}';
  }
}
