import '../models/tipo_movimentacao.dart';
import '../services/gerenciador_financeiro.dart';

/// Cadastra movimentações fictícias, úteis para testar e para o vídeo.
///
/// Totais esperados: receitas R$ 5.700,00, despesas R$ 2.092,30 e
/// saldo R$ 3.607,70.
void carregarDadosDeExemplo(GerenciadorFinanceiro gerenciador) {
  final hoje = DateTime.now();
  DateTime diasAtras(int dias) => hoje.subtract(Duration(days: dias));

  const receita = TipoMovimentacao.receita;
  const despesa = TipoMovimentacao.despesa;

  gerenciador.cadastrar(
    descricao: 'Salário do mês',
    valor: 4500.00,
    tipo: receita,
    categoria: 'Salário',
    data: diasAtras(10),
  );
  gerenciador.cadastrar(
    descricao: 'Aluguel do apartamento',
    valor: 1200.00,
    tipo: despesa,
    categoria: 'Moradia',
    data: diasAtras(9),
  );
  gerenciador.cadastrar(
    descricao: 'Compras no supermercado',
    valor: 450.30,
    tipo: despesa,
    categoria: 'Alimentação',
    data: diasAtras(8),
  );
  gerenciador.cadastrar(
    descricao: 'Conta de luz',
    valor: 185.90,
    tipo: despesa,
    categoria: 'Contas',
    data: diasAtras(7),
  );
  gerenciador.cadastrar(
    descricao: 'Site para cliente (freela)',
    valor: 1200.00,
    tipo: receita,
    categoria: 'Freelance',
    data: diasAtras(6),
  );
  gerenciador.cadastrar(
    descricao: 'Corridas de aplicativo',
    valor: 62.50,
    tipo: despesa,
    categoria: 'Transporte',
    data: diasAtras(5),
  );
  gerenciador.cadastrar(
    descricao: 'Farmácia',
    valor: 89.70,
    tipo: despesa,
    categoria: 'Saúde',
    data: diasAtras(4),
  );
  gerenciador.cadastrar(
    descricao: 'Cinema com amigos',
    valor: 48.00,
    tipo: despesa,
    categoria: 'Lazer',
    data: diasAtras(3),
  );
  gerenciador.cadastrar(
    descricao: 'Streaming de música',
    valor: 55.90,
    tipo: despesa,
    categoria: 'Assinaturas',
    data: diasAtras(2),
  );
}
