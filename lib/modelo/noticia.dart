const categorias = ['Académico', 'Becas', 'Eventos', 'Servicios'];

class Noticia {
  final String titulo, categoria, autor, contenido;
  final DateTime fecha;
  const Noticia(
    this.titulo,
    this.categoria,
    this.autor,
    this.contenido,
    this.fecha,
  );
  factory Noticia.deJson(Map<String, dynamic> dato) => Noticia(
    dato['titulo'],
    dato['categoria'],
    dato['autor'],
    dato['contenido'],
    DateTime.parse(dato['fecha']),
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
