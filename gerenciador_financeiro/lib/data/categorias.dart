import '../models/tipo_movimentacao.dart';

/// Categorias sugeridas no cadastro de receitas.
const List<String> categoriasDeReceita = [
  'Salário',
  'Freelance',
  'Investimentos',
  'Vendas',
  'Presentes',
];

/// Categorias sugeridas no cadastro de despesas.
const List<String> categoriasDeDespesa = [
  'Alimentação',
  'Moradia',
  'Transporte',
  'Saúde',
  'Educação',
  'Lazer',
  'Contas',
  'Assinaturas',
];

/// Devolve as categorias sugeridas para o [tipo] escolhido.
List<String> categoriasSugeridas(TipoMovimentacao tipo) => switch (tipo) {
  TipoMovimentacao.receita => categoriasDeReceita,
  TipoMovimentacao.despesa => categoriasDeDespesa,
};
