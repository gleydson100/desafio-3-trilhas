import 'dart:io';

/// Pinta textos no terminal com códigos ANSI.
///
/// Se o terminal não suportar cores, o texto aparece sem alteração.
class Cor {
  static final bool _ativo = stdout.supportsAnsiEscapes;

  static String _aplicar(String codigo, String texto) =>
      _ativo ? '\x1B[${codigo}m$texto\x1B[0m' : texto;

  static String verde(String texto) => _aplicar('32', texto);
  static String vermelho(String texto) => _aplicar('31', texto);
  static String amarelo(String texto) => _aplicar('33', texto);
  static String ciano(String texto) => _aplicar('36', texto);
  static String cinza(String texto) => _aplicar('90', texto);
  static String negrito(String texto) => _aplicar('1', texto);
}
