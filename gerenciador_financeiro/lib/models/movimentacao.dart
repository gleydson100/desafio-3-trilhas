import 'tipo_movimentacao.dart';

/// Uma receita ou despesa registrada no gerenciador.
class Movimentacao {
  /// Identificador único, gerado automaticamente pelo gerenciador.
  final int id;

  /// Texto livre que explica a movimentação (ex.: "Aluguel").
  final String descricao;

  /// Valor sempre positivo, em reais. O [tipo] diz se ele entra ou sai.
  final double valor;

  /// Receita (dinheiro que entra) ou despesa (dinheiro que sai).
  final TipoMovimentacao tipo;

  /// Categoria usada nos filtros e no resumo (ex.: "Alimentação").
  final String categoria;

  /// Data do registro. Se não for informada, usa o momento atual.
  final DateTime data;

  Movimentacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
    DateTime? data,
  }) : data = data ?? DateTime.now();

  /// Verdadeiro quando a movimentação é uma receita.
  bool get ehReceita => tipo == TipoMovimentacao.receita;

  /// Verdadeiro quando a movimentação é uma despesa.
  bool get ehDespesa => tipo == TipoMovimentacao.despesa;

  @override
  String toString() =>
      '#$id | ${tipo.rotulo} | $descricao | $categoria | '
      '${valor.toStringAsFixed(2)}';
}
