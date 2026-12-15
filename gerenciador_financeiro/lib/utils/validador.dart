import '../exceptions/excecoes.dart';
import 'formatador.dart';

/// Maior valor aceito em uma única movimentação (R$ 1 bilhão).
const double valorMaximoPermitido = 1000000000;

/// Quantidade máxima de caracteres de uma descrição.
const int tamanhoMaximoDescricao = 60;

/// Quantidade máxima de caracteres do nome de uma categoria.
const int tamanhoMaximoCategoria = 25;

/// Remove espaços sobrando e garante que o texto não esteja vazio.
///
/// [campo] é usado na mensagem de erro, por exemplo "A descrição".
String validarTexto(
  String texto,
  String campo, {
  int maximo = tamanhoMaximoDescricao,
}) {
  final limpo = texto.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (limpo.isEmpty) {
    throw ValidacaoException('$campo não pode ficar vazia.');
  }
  if (limpo.length > maximo) {
    throw ValidacaoException('$campo pode ter no máximo $maximo caracteres.');
  }
  return limpo;
}

/// Garante que o valor é finito, positivo e está dentro do limite.
/// Devolve o valor arredondado para centavos.
double validarValor(double valor) {
  if (valor.isNaN || valor.isInfinite) {
    throw ValidacaoException('O valor precisa ser um número finito.');
  }
  if (valor <= 0) {
    throw ValidacaoException('O valor precisa ser maior que zero.');
  }
  if (valor > valorMaximoPermitido) {
    throw ValidacaoException(
      'O valor máximo permitido é ${formatarReais(valorMaximoPermitido)}.',
    );
  }

  final arredondado = (valor * 100).round() / 100;
  if (arredondado == 0) {
    throw ValidacaoException('O menor valor aceito é R\$ 0,01.');
  }
  return arredondado;
}

/// Converte o texto digitado em um valor numérico válido.
///
/// Aceita o formato brasileiro ("1.250,90"), o formato com ponto ("1250.90")
/// e o prefixo "R$" ("R$ 80").
double converterValor(String entrada) {
  var texto = entrada.trim();
  if (texto.isEmpty) {
    throw ValidacaoException('O valor não pode ficar vazio.');
  }

  texto = texto
      .replaceAll(RegExp(r'R\$', caseSensitive: false), '')
      .replaceAll(' ', '');

  // Com vírgula, segue o padrão brasileiro: o ponto separa os milhares e a
  // vírgula separa os centavos.
  if (texto.contains(',')) {
    texto = texto.replaceAll('.', '').replaceAll(',', '.');
  }

  final numero = double.tryParse(texto);
  if (numero == null) {
    throw ValidacaoException(
      '"${entrada.trim()}" não é um valor válido. '
      'Digite apenas números, por exemplo: 150,75',
    );
  }
  return validarValor(numero);
}

/// Converte o texto digitado em uma opção de menu entre [minimo] e [maximo].
int converterOpcao(String texto, int minimo, int maximo) {
  final numero = int.tryParse(texto.trim());
  if (numero == null || numero < minimo || numero > maximo) {
    throw ValidacaoException(
      'Opção inválida! Digite um número de $minimo a $maximo.',
    );
  }
  return numero;
}

/// Converte o texto digitado em um identificador (número inteiro, 0 ou mais).
int converterId(String texto) {
  final id = int.tryParse(texto.trim());
  if (id == null || id < 0) {
    throw ValidacaoException(
      'ID inválido! Digite um número inteiro, por exemplo: 3.',
    );
  }
  return id;
}
