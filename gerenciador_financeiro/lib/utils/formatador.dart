/// Formata um número no padrão brasileiro: R$ 1.234,56 (ou -R$ 1.234,56).
String formatarReais(double valor) {
  final centavosTotais = (valor * 100).round();
  final negativo = centavosTotais < 0;
  final absoluto = centavosTotais.abs();
  final reais = (absoluto ~/ 100).toString();
  final centavos = (absoluto % 100).toString().padLeft(2, '0');

  // Coloca um ponto a cada três dígitos, contando da direita para a esquerda.
  final reaisComPontos = StringBuffer();
  for (var i = 0; i < reais.length; i++) {
    reaisComPontos.write(reais[i]);
    final digitosRestantes = reais.length - i - 1;
    if (digitosRestantes > 0 && digitosRestantes % 3 == 0) {
      reaisComPontos.write('.');
    }
  }

  return '${negativo ? '-' : ''}R\$ $reaisComPontos,$centavos';
}

/// Formata uma data como dd/mm/aaaa.
String formatarData(DateTime data) {
  String doisDigitos(int numero) => numero.toString().padLeft(2, '0');
  return '${doisDigitos(data.day)}/${doisDigitos(data.month)}/${data.year}';
}

/// Formata um percentual com uma casa decimal: 57,4%.
String formatarPercentual(double percentual) =>
    '${percentual.toStringAsFixed(1).replaceAll('.', ',')}%';
