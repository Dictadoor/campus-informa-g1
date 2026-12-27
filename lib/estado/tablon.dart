import 'package:flutter/foundation.dart';

import '../modelo/noticia.dart';
import '../datos/repositorio.dart';

sealed class Estado {}

final class Cargando extends Estado {}

final class Vacio extends Estado {}

final class Fallo extends Estado {}

final class Datos extends Estado {
  final List<Noticia> noticias;
  Datos(this.noticias);
}

class Tablon extends ChangeNotifier {
  final Repositorio repositorio;
  Tablon(this.repositorio);
  Estado estado = Cargando();
  List<Noticia> _todas = [];
  String consulta = '';
  bool _cerrado = false;
  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }

  Future<void> cargar({bool simularFallo = false}) async {
    estado = Cargando();
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 750));
      if (simularFallo) throw const FormatException('Simulación');
      _todas = await repositorio.leer();
      if (!_cerrado) buscar(consulta);
    } catch (_) {
      if (_cerrado) return;
      estado = Fallo();
      notifyListeners();
    }
  }

  void buscar(String texto) {
    consulta = texto;
    final clave = texto.trim().toLowerCase();
    final lista = _todas
        .where(
          (n) =>
              '${n.titulo} ${n.categoria} ${n.autor} ${n.resumen} ${n.contenido}'
                  .toLowerCase()
                  .contains(clave),
        )
        .toList();
    estado = lista.isEmpty ? Vacio() : Datos(lista);
    notifyListeners();
  }

  void marcarLeida(Noticia noticia) {
    if (noticia.leida || !_todas.contains(noticia)) return;
    noticia.marcarLeida();
    notifyListeners();
  }

  void publicar(Noticia noticia) {
    repositorio.agregar(noticia);
    _todas = [noticia, ..._todas];
    buscar('');
  }
}
