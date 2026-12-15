import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';
import 'package:test/test.dart';

void main() {
  late GerenciadorFinanceiro gerenciador;

  setUp(() {
    gerenciador = GerenciadorFinanceiro(tempoDeCarregamento: Duration.zero);
    gerenciador.cadastrar(
      descricao: 'Salário',
      valor: 3000,
      tipo: TipoMovimentacao.receita,
      categoria: 'Salário',
    );
    gerenciador.cadastrar(
      descricao: 'Aluguel',
      valor: 1200,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Moradia',
    );
    gerenciador.cadastrar(
      descricao: 'Mercado',
      valor: 350.40,
      tipo: TipoMovimentacao.despesa,
      categoria: 'Alimentação',
    );
    gerenciador.cadastrar(
      descricao: 'Padaria',
      valor: 49.60,
      tipo: TipoMovimentacao.despesa,
      categoria: '  alimentação ',
    );
  });

  group('Cadastro', () {
    test('gera IDs únicos e sequenciais', () {
      expect(gerenciador.movimentacoes.map((m) => m.id).toList(), [1, 2, 3, 4]);
    });

    test('padroniza categorias digitadas de formas diferentes', () {
      expect(gerenciador.buscarPorId(4).categoria, 'Alimentação');
    });

    test('não reaproveita o ID de uma movimentação removida', () {
      gerenciador.removerPorId(4);
      final nova = gerenciador.cadastrar(
        descricao: 'Cinema',
        valor: 30,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Lazer',
      );
      expect(nova.id, 5);
    });
  });

  group('Validação', () {
    test('recusa descrição vazia', () {
      expect(
        () => gerenciador.cadastrar(
          descricao: '   ',
          valor: 10,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Lazer',
        ),
        throwsA(isA<ValidacaoException>()),
      );
    });

    test('recusa categoria vazia', () {
      expect(
        () => gerenciador.cadastrar(
          descricao: 'Lanche',
          valor: 10,
          tipo: TipoMovimentacao.despesa,
          categoria: '',
        ),
        throwsA(isA<ValidacaoException>()),
      );
    });

    test('recusa valores zero, negativos, NaN e infinitos', () {
      for (final valor in [0.0, -10.0, double.nan, double.infinity]) {
        expect(
          () => gerenciador.cadastrar(
            descricao: 'Teste',
            valor: valor,
            tipo: TipoMovimentacao.despesa,
            categoria: 'Lazer',
          ),
          throwsA(isA<ValidacaoException>()),
          reason: 'valor: $valor',
        );
      }
    });

    test('converte valores digitados no formato brasileiro', () {
      expect(converterValor('1.250,90'), 1250.90);
      expect(converterValor('R\$ 80'), 80.0);
      expect(converterValor('19.99'), 19.99);
      expect(converterValor('0,5'), 0.5);
    });

    test('recusa textos que não são valores válidos', () {
      for (final entrada in [
        '',
        'abc',
        '12a',
        'NaN',
        'Infinity',
        '1e999',
        '-5',
        '0',
      ]) {
        expect(
          () => converterValor(entrada),
          throwsA(isA<ValidacaoException>()),
          reason: 'entrada: "$entrada"',
        );
      }
    });

    test('recusa opções e IDs inválidos', () {
      expect(
        () => converterOpcao('9', 0, 5),
        throwsA(isA<ValidacaoException>()),
      );
      expect(
        () => converterOpcao('x', 0, 5),
        throwsA(isA<ValidacaoException>()),
      );
      expect(() => converterId('-1'), throwsA(isA<ValidacaoException>()));
      expect(converterId(' 3 '), 3);
    });
  });

  group('Filtros', () {
    test('por tipo', () {
      expect(gerenciador.filtrarPorTipo(TipoMovimentacao.receita).length, 1);
      expect(gerenciador.filtrarPorTipo(TipoMovimentacao.despesa).length, 3);
    });

    test('por categoria, sem diferenciar maiúsculas', () {
      final resultado = gerenciador.filtrarPorCategoria('ALIMENTAÇÃO');
      expect(resultado.map((m) => m.descricao).toList(), [
        'Mercado',
        'Padaria',
      ]);
    });
  });

  group('Remoção', () {
    test('atualiza os totais', () {
      gerenciador.removerPorId(2);
      expect(gerenciador.totalDespesas, closeTo(400, 0.001));
      expect(gerenciador.saldo, closeTo(2600, 0.001));
    });

    test('ID inexistente lança exceção', () {
      expect(
        () => gerenciador.removerPorId(99),
        throwsA(isA<MovimentacaoNaoEncontradaException>()),
      );
    });
  });

  group('Resumo', () {
    test('calcula totais, saldo e gastos por categoria', () async {
      final resumo = await gerenciador.gerarResumo();

      expect(resumo.totalReceitas, closeTo(3000, 0.001));
      expect(resumo.totalDespesas, closeTo(1600, 0.001));
      expect(resumo.saldo, closeTo(1400, 0.001));
      expect(resumo.gastosPorCategoria.keys.toList(), [
        'Moradia',
        'Alimentação',
      ]);
      expect(resumo.gastosPorCategoria['Alimentação'], closeTo(400, 0.001));
    });

    test('saldo pode ficar negativo', () {
      gerenciador.removerPorId(1);
      expect(gerenciador.saldo, closeTo(-1600, 0.001));
      expect(formatarReais(gerenciador.saldo), '-R\$ 1.600,00');
    });

    test('dados de exemplo batem com os totais esperados', () {
      final exemplo = GerenciadorFinanceiro();
      carregarDadosDeExemplo(exemplo);
      expect(formatarReais(exemplo.totalReceitas), 'R\$ 5.700,00');
      expect(formatarReais(exemplo.totalDespesas), 'R\$ 2.092,30');
      expect(formatarReais(exemplo.saldo), 'R\$ 3.607,70');
    });
  });

  group('Formatação', () {
    test('valores em reais com duas casas decimais', () {
      expect(formatarReais(1234.5), 'R\$ 1.234,50');
      expect(formatarReais(1000000), 'R\$ 1.000.000,00');
      expect(formatarReais(0.004), 'R\$ 0,00');
      expect(formatarReais(-80.0), '-R\$ 80,00');
    });
  });
}
