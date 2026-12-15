/// Uma "fotografia" dos números financeiros, gerada pelo gerenciador.
class ResumoFinanceiro {
  final double totalReceitas;
  final double totalDespesas;
  final double saldo;

  /// Total gasto em cada categoria, da maior para a menor despesa.
  final Map<String, double> gastosPorCategoria;

  final int quantidadeMovimentacoes;

  ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.saldo,
    required Map<String, double> gastosPorCategoria,
    required this.quantidadeMovimentacoes,
  }) : gastosPorCategoria = Map.unmodifiable(gastosPorCategoria);
}
