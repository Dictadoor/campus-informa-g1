import 'dart:convert';

import 'package:flutter/services.dart';

import '../modelo/noticia.dart';

abstract interface class Repositorio {
  Future<List<Noticia>> leer();
  void agregar(Noticia noticia);
}

class RepositorioLocal implements Repositorio {
  final _nuevas = <Noticia>[];
  List<Noticia>? _iniciales;

  @override
  Future<List<Noticia>> leer() async {
    // Al reintentar se conservan las marcas de lectura de esta sesión.
    final iniciales = _iniciales ??= await _cargarIniciales();
    return [..._nuevas, ...iniciales];
  }

  Future<List<Noticia>> _cargarIniciales() async {
    final texto = await rootBundle.loadString('assets/noticias.json');
    final filas = (jsonDecode(texto) as List).cast<Map<String, dynamic>>();
    return filas.map(Noticia.deJson).toList();
  }

  @override
  void agregar(Noticia noticia) => _nuevas.insert(0, noticia);
}
