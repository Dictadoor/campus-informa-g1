const categorias = ['Académico', 'Becas', 'Eventos', 'Servicios'];

class Noticia {
  final String titulo, categoria, autor, contenido, resumen;
  final DateTime fecha;
  bool _leida;
  bool get leida => _leida;

  Noticia(
    this.titulo,
    this.categoria,
    this.autor,
    this.contenido,
    this.fecha, {
    String? resumen,
    this._leida = false,
  }) : resumen = resumen ?? _resumir(contenido);

  static String _resumir(String texto) {
    final palabras = texto.trim().split(RegExp(r'\s+'));
    final inicio = palabras.take(16).join(' ');
    return palabras.length > 16 ? '$inicio…' : inicio;
  }

  void marcarLeida() => _leida = true;

  factory Noticia.deJson(Map<String, dynamic> dato) => Noticia(
    dato['titulo'],
    dato['categoria'],
    dato['autor'],
    dato['contenido'],
    DateTime.parse(dato['fecha']),
    resumen: dato['resumen'],
    leida: dato['leida'] ?? false,
  );
  String get dia => '${fecha.day}/${fecha.month}/${fecha.year}';
}

String? validarTitulo(String? valor) =>
    (valor ?? '').trim().length < 5 ? 'Escribe al menos 5 caracteres' : null;
String? validarAutor(String? valor) =>
    (valor ?? '').trim().isEmpty ? 'Indica quién publica' : null;
String? validarContenido(String? valor) =>
    (valor ?? '').trim().length < 20 ? 'Escribe al menos 20 caracteres' : null;
String? validarCategoria(String? valor) =>
    categorias.contains(valor) ? null : 'Elige una categoría';
