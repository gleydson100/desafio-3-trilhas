import 'dart:convert';
import 'dart:io';

import '../exceptions/excecoes.dart';
import '../utils/validador.dart';
import 'cores.dart';

/// Nome exibido no cabeçalho do sistema.
const String nomeDoSistema = 'Cofrinho';

// -----------------------------------------------------------------------------
// Saída: mensagens padronizadas
// -----------------------------------------------------------------------------

/// Mostra um título centralizado entre linhas duplas.
void imprimirTitulo(String titulo) {
  const largura = 60;
  final texto = ' $titulo ';
  final sobra = largura - texto.length;
  final esquerda = sobra ~/ 2;
  print('');
  print(Cor.ciano('${'═' * esquerda}$texto${'═' * (sobra - esquerda)}'));
}

void imprimirSucesso(String mensagem) => print(Cor.verde('[OK] $mensagem'));

void imprimirErro(String mensagem) => print(Cor.vermelho('[ERRO] $mensagem'));

void imprimirAviso(String mensagem) => print(Cor.amarelo('[!] $mensagem'));

// -----------------------------------------------------------------------------
// Entrada: leitura do teclado com stdin.readLineSync()
// -----------------------------------------------------------------------------

/// Mostra o [rotulo] e devolve o que o usuário digitou, sem espaços nas pontas.
///
/// Lança [EntradaEncerradaException] se o teclado parar de enviar dados.
String lerTexto(String rotulo) {
  stdout.write(rotulo);
  final linha = _lerLinhaDoTeclado();
  if (linha == null) {
    throw EntradaEncerradaException();
  }
  return linha.trim();
}

/// Repete a pergunta até que [converter] aceite a resposta.
///
/// Cada tentativa inválida mostra a mensagem da [ValidacaoException] e o
/// programa continua rodando normalmente.
T lerAteSerValido<T>(String rotulo, T Function(String texto) converter) {
  while (true) {
    final texto = lerTexto(rotulo);
    try {
      return converter(texto);
    } on ValidacaoException catch (erro) {
      imprimirErro(erro.mensagem);
    }
  }
}

/// Lê uma opção numérica de menu entre [minimo] e [maximo].
int lerOpcao(String rotulo, {required int minimo, required int maximo}) =>
    lerAteSerValido(rotulo, (texto) => converterOpcao(texto, minimo, maximo));

/// Faz uma pergunta de sim ou não.
bool perguntarSimNao(String pergunta) => lerAteSerValido(
  '$pergunta (s/n): ',
  (texto) => switch (texto.toLowerCase()) {
    's' || 'sim' => true,
    'n' || 'nao' || 'não' => false,
    _ => throw ValidacaoException('Responda com "s" para sim ou "n" para não.'),
  },
);

/// Pausa até o usuário apertar ENTER, para dar tempo de ler o resultado.
void aguardarEnter() {
  print('');
  lerTexto(Cor.cinza('Pressione ENTER para voltar ao menu...'));
}

/// Lê uma linha com stdin.readLineSync() sem estragar os acentos.
///
/// A linha é lida "crua" (latin1 não altera nenhum byte) e depois
/// decodificada como UTF-8, que é o padrão dos terminais modernos. Se não for
/// UTF-8 válido (terminais antigos do Windows), usa a codificação do sistema.
String? _lerLinhaDoTeclado() {
  final linha = stdin.readLineSync(encoding: latin1);
  if (linha == null) return null;

  final bytes = latin1.encode(linha);
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return Platform.isWindows
        ? systemEncoding.decode(bytes)
        : utf8.decode(bytes, allowMalformed: true);
  }
}
