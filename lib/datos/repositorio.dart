import 'dart:convert';

import 'package:flutter/services.dart';

import '../modelo/noticia.dart';

abstract interface class Repositorio {
  Future<List<Noticia>> leer();
  void agregar(Noticia noticia);
}

class RepositorioLocal implements Repositorio {
  final _nuevas = <Noticia>[];
  @override
  Future<List<Noticia>> leer() async {
    final texto = await rootBundle.loadString('assets/noticias.json');
    final filas = (jsonDecode(texto) as List).cast<Map<String, dynamic>>();
    return [..._nuevas, ...filas.map(Noticia.deJson)];
  }

  @override
  void agregar(Noticia noticia) => _nuevas.insert(0, noticia);
}
