# Cofrinho: Meu Gerenciador Financeiro

> Desafio 3: Meu Gerenciador Financeiro

| | |
|---|---|
| **Integrante** | Gleydson (trabalho individual) |
| **Trilha** | Trilha de Desenvolvimento Mobile |
| **Vídeo de apresentação** | [Assistir no Google Drive](https://drive.google.com/file/d/1bMX3KSjH4dSGWhP6INWPiTcHaFB_SGEj/view?usp=sharing) |

## Sobre o projeto

O **Cofrinho** é um gerenciador financeiro que funciona no terminal, feito em
Dart puro, sem Flutter, banco de dados ou APIs externas. Com ele você registra
receitas e despesas, consulta e filtra as movimentações, remove registros e
acompanha o saldo e os gastos por categoria. Os dados ficam na memória enquanto
o programa está aberto.

## Funcionalidades

- **Boas-vindas** com o nome do sistema e um menu interativo colorido.
- **Cadastrar** receitas e despesas com descrição, valor e categoria. Cada
  movimentação recebe um **ID único** gerado automaticamente.
- **Categorias sugeridas** para cada tipo, com a opção de criar uma nova.
- **Listar** todas as movimentações em tabela, com data, tipo, categoria,
  descrição e valor.
- **Filtrar** por tipo (receitas ou despesas) ou por categoria.
- **Remover** uma movimentação pelo ID, com confirmação, mostrando o saldo
  antes e depois.
- **Resumo financeiro** com total de receitas, total de despesas, saldo e
  gastos por categoria, com percentual e gráfico de barras. O carregamento é
  assíncrono e mostra uma animação de "Carregando...".
- **Dados fictícios** opcionais, carregados ao iniciar, para testar rápido.
- **Validação de dados**:
  - o valor precisa ser numérico, positivo e finito (`abc`, `-5`, `0`, `NaN`
    e `Infinity` são recusados);
  - descrição e categoria não podem ficar vazias;
  - opções inválidas e IDs inexistentes mostram uma mensagem de erro e o
    programa continua rodando.
- Valores sempre exibidos em reais, com duas casas decimais (`R$ 1.234,56`).
  O saldo pode ficar negativo.

## Conceitos de Dart utilizados

| Conceito | Onde |
|---|---|
| Classe `Movimentacao` com atributos e construtor | `lib/models/movimentacao.dart` |
| Enum `TipoMovimentacao` (receita/despesa) | `lib/models/tipo_movimentacao.dart` |
| Serviço com as regras financeiras | `lib/services/gerenciador_financeiro.dart` |
| `List` para guardar as movimentações | `_movimentacoes` em `GerenciadorFinanceiro` |
| `Map` para agrupar despesas por categoria | `gastosPorCategoria()` em `GerenciadorFinanceiro` |
| `Future`, `async`, `await` e `Future.delayed` | `gerarResumo()` no serviço e `telaResumo()` em `lib/ui/telas.dart` |
| `try/catch` e exceções personalizadas | `bin/gerenciador_financeiro.dart` e `lib/exceptions/excecoes.dart` |
| Leitura com `stdin.readLineSync()` | `lib/ui/console.dart` |
| Funções, condicionais e laços | Em todo o projeto (menu com `while` e `switch`) |

## Estrutura de pastas

```
gerenciador_financeiro/
├── bin/
│   └── gerenciador_financeiro.dart   # main(): menu principal e try/catch
├── lib/
│   ├── gerenciador_financeiro.dart   # exporta tudo o que está em lib
│   ├── data/                         # categorias e dados fictícios
│   ├── exceptions/                   # exceções personalizadas
│   ├── models/                       # Movimentacao, TipoMovimentacao, ResumoFinanceiro
│   ├── services/                     # GerenciadorFinanceiro (regras de negócio)
│   ├── ui/                           # telas, leitura do teclado e cores
│   └── utils/                        # formatação (R$) e validações
├── test/
│   └── gerenciador_financeiro_test.dart
├── analysis_options.yaml
├── pubspec.yaml
└── README.md
```

## Como executar

Pré-requisito: [Dart SDK](https://dart.dev/get-dart) 3.8 ou mais recente.

```bash
git clone https://github.com/gleydson100/desafio-3-trilhas.git
cd desafio-3-trilhas/gerenciador_financeiro
dart pub get
dart run
```

Para rodar os testes automatizados:

```bash
dart test
```

### Exemplo de uso

1. Ao abrir, responda `s` para carregar os dados fictícios.
2. Escolha `5` para ver o resumo: receitas **R$ 5.700,00**, despesas
   **R$ 2.092,30** e saldo **R$ 3.607,70**.
3. Escolha `4`, remova o ID `2` (aluguel de R$ 1.200,00) e veja o saldo
   passar para **R$ 4.807,70**.

## Roteiro de testes

| Teste | Como fazer | Resultado esperado |
|---|---|---|
| Cadastro e listagem | Opção 1, depois opção 2 | A nova movimentação aparece com ID, data e valor |
| Filtro por tipo | Opção 3 → 1 → 2 | Aparecem só as despesas |
| Filtro por categoria | Opção 3 → 2 → escolher "Moradia" | Aparecem só as movimentações de Moradia |
| Remoção | Opção 4 → ID existente → `s` | Saldo e totais são atualizados |
| Resumo assíncrono | Opção 5 | "Carregando resumo financeiro..." aparece antes do resultado |
| Valor inválido | Digitar `abc`, `-10`, `0`, `NaN` ou `Infinity` no valor | Mensagem de erro e nova pergunta |
| Texto vazio | Apertar ENTER na descrição | "A descrição não pode ficar vazia." |
| Opção inválida | Digitar `9` ou `x` no menu | Mensagem de erro, o menu continua |
| ID inexistente | Opção 4 → ID `999` | "Não existe movimentação com o ID 999." |

## Uso de Inteligência Artificial

Usei o **Claude** (assistente de IA da Anthropic) como apoio neste projeto.

A Inteligência Artificial foi utilizada estritamente como **ferramenta auxiliar** durante o desenvolvimento deste projeto, sem substituir a autoria ou o controle sobre o código.

- **Como a IA auxiliou:** usada para tirar dúvidas pontuais sobre conceitos de Dart (como programação assíncrona com `Future`/`async`/`await` e tratamento de exceções com `try/catch`), revisar a organização das pastas (`models`, `services`, `ui`, `utils`) e apoiar na revisão da documentação.
- **Desenvolvimento e decisões:** toda a estruturação, implementação das regras de negócio, definição das categorias, mensagens do terminal e gravação da demonstração foram conduzidas por mim.
- **Validação:** o funcionamento do sistema foi verificado manualmente executando `dart run` com o roteiro de testes, conferindo os cálculos de saldo e rodando `dart test` e `dart analyze`.
