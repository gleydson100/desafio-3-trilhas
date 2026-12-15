/// Os dois tipos possíveis de movimentação financeira.
enum TipoMovimentacao {
  receita('Receita', 'Receitas'),
  despesa('Despesa', 'Despesas');

  const TipoMovimentacao(this.rotulo, this.rotuloPlural);

  /// Nome amigável exibido no terminal (ex.: "Receita").
  final String rotulo;

  /// Nome no plural, usado nos filtros (ex.: "Receitas").
  final String rotuloPlural;
}
