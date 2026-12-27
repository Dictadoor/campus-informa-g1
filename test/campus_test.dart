import 'package:flutter/services.dart';
import 'package:campus_informa/main.dart';
import 'package:campus_informa/datos/repositorio.dart';
import 'package:campus_informa/estado/tablon.dart';
import 'package:campus_informa/modelo/noticia.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Convierte fecha y datos de JSON', () {
    final n = Noticia.deJson({
      'titulo': 'Curso',
      'categoria': 'Eventos',
      'autor': 'Club',
      'contenido': 'Taller',
      'resumen': 'Introducción al curso',
      'leida': true,
      'fecha': '2026-12-23',
    });
    expect(n.dia, '23/12/2026');
    expect(n.categoria, 'Eventos');
    expect(n.resumen, 'Introducción al curso');
    expect(n.leida, isTrue);
  });
  test('Un aviso nuevo empieza sin leer y resume sin cortar palabras', () {
    const texto =
        'Uno dos tres cuatro cinco seis siete ocho nueve diez once doce trece catorce quince dieciséis diecisiete';
    final n = Noticia('Curso', 'Eventos', 'Club', texto, DateTime(2026));
    expect(n.leida, isFalse);
    expect(n.resumen, '${texto.split(' diecisiete').first}…');
    expect(n.contenido, texto);
  });
  test('Solo se marca la noticia elegida aunque se repita el título', () {
    final tablon = Tablon(RepositorioLocal());
    addTearDown(tablon.dispose);
    Noticia crear() => Noticia(
      'Taller',
      'Eventos',
      'Club',
      'Sesión de programación',
      DateTime(2026),
    );
    final primera = crear();
    final segunda = crear();
    tablon.publicar(primera);
    tablon.publicar(segunda);
    var cambios = 0;
    tablon.addListener(() => cambios++);
    tablon.marcarLeida(primera);
    tablon.marcarLeida(primera);
    expect(primera.leida, isTrue);
    expect(segunda.leida, isFalse);
    expect(cambios, 1);
  });
  test('Título de cinco caracteres sin espacios exteriores', () {
    expect(validarTitulo('  Hola  '), isNotNull);
    expect(validarTitulo('Curso'), isNull);
  });
  test(
    'Autor en blanco no es válido',
    () => expect(validarAutor('   '), isNotNull),
  );
  test('Descripción exige veinte caracteres', () {
    expect(validarContenido('1234567890123456789 '), isNotNull);
    expect(validarContenido('12345678901234567890'), isNull);
  });
  test('Categoría debe estar en el catálogo', () {
    expect(validarCategoria(null), isNotNull);
    expect(validarCategoria('Otra'), isNotNull);
    expect(validarCategoria('Servicios'), isNull);
  });

  Future<void> inicio(WidgetTester t) async {
    rootBundle.evict('assets/noticias.json');
    await t.pumpWidget(Campus(RepositorioLocal()));
    expect(find.text('Cargando noticias…'), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(
      find.text('Abren las postulaciones a becas de movilidad'),
      findsOneWidget,
    );
  }

  testWidgets(
    'Marcar como leída cambia el icono y conserva el filtro al reintentar',
    (t) async {
      await inicio(t);
      await t.enterText(find.byType(TextField), 'entre semana');
      await t.pumpAndSettle();
      final titulo = find.text('Biblioteca amplía su horario en exámenes');
      expect(find.byIcon(Icons.mail_outline), findsOneWidget);
      expect(find.text('Sin leer'), findsOneWidget);
      await t.tap(titulo);
      await t.pumpAndSettle();
      final marcar = find.text('Marcar como leída');
      await t.ensureVisible(marcar);
      await t.tap(marcar);
      await t.pumpAndSettle();
      expect(find.text('Marcada como leída'), findsOneWidget);
      expect(marcar, findsNothing);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('entre semana'), findsOneWidget);
      expect(find.text('Leída'), findsOneWidget);
      expect(find.byIcon(Icons.drafts_outlined), findsOneWidget);
      expect(find.byIcon(Icons.mail_outline), findsNothing);
      await t.tap(find.byTooltip('Simular error de carga'));
      await t.pumpAndSettle();
      await t.tap(find.text('Reintentar'));
      await t.pumpAndSettle();
      expect(find.text('Leída'), findsOneWidget);
      await t.tap(titulo);
      await t.pumpAndSettle();
      expect(find.text('Marcada como leída'), findsOneWidget);
    },
  );
  testWidgets(
    'Abrir sin marcar conserva el sobre cerrado en pantalla pequeña',
    (t) async {
      await t.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await inicio(t);
      await t.enterText(find.byType(TextField), 'prototipos');
      await t.pumpAndSettle();
      await t.tap(find.text('Taller de prototipos con Flutter'));
      await t.pumpAndSettle();
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('Sin leer'), findsOneWidget);
      expect(find.byIcon(Icons.mail_outline), findsOneWidget);
    },
  );
  testWidgets('Buscar, abrir, volver, vaciar y recuperar tras error', (
    t,
  ) async {
    await inicio(t);
    await t.enterText(find.byType(TextField), ' BIBLIOTECA ');
    await t.pumpAndSettle();
    final titulo = find.text('Biblioteca amplía su horario en exámenes');
    await t.tap(titulo);
    await t.pumpAndSettle();
    expect(find.text('Biblioteca Central'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text(' BIBLIOTECA '), findsOneWidget);
    await t.enterText(find.byType(TextField), 'zzz');
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Simular error de carga'));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    await t.tap(find.text('Reintentar'));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('zzz'), findsOneWidget);
    expect(find.text('No se encontraron noticias'), findsOneWidget);
    await t.tap(find.text('Limpiar búsqueda'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Simular error de carga'));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    await t.tap(find.text('Reintentar'));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(titulo, findsOneWidget);
  });
  testWidgets('Rechaza el formulario vacío y publica una noticia válida', (
    t,
  ) async {
    await inicio(t);
    await t.tap(find.text('Publicar aviso'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Publicar'));
    await t.tap(find.text('Publicar'));
    await t.pumpAndSettle();
    expect(find.text('Indica quién publica'), findsOneWidget);
    expect(find.text('Elige una categoría'), findsOneWidget);
    final campos = find.byType(TextFormField);
    await t.enterText(campos.at(0), '      ');
    await t.tap(find.text('Categoría'));
    await t.pumpAndSettle();
    await t.tap(find.text('Eventos').last);
    await t.pumpAndSettle();
    await t.enterText(campos.at(1), 'Club');
    await t.enterText(campos.at(2), 'Feria en el campus A');
    await t.ensureVisible(find.text('Publicar'));
    await t.pumpAndSettle();
    await t.tap(find.text('Publicar'));
    await t.pumpAndSettle();
    expect(find.text('Escribe al menos 5 caracteres'), findsOneWidget);
    expect(find.text('Nuevo aviso'), findsOneWidget);
    expect(find.text('Escribe al menos 20 caracteres'), findsNothing);
    await t.enterText(campos.at(0), 'Feria de ciencias');
    await t.ensureVisible(find.text('Publicar'));
    await t.pumpAndSettle();
    await t.tap(find.text('Publicar'));
    await t.pumpAndSettle();
    expect(find.text('Feria de ciencias'), findsOneWidget);
    await t.tap(find.byTooltip('Simular error de carga'));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    await t.tap(find.text('Reintentar'));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('Feria de ciencias'), findsOneWidget);
  });
}
