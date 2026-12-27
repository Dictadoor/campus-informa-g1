import 'package:material_ui/material_ui.dart';

import '../modelo/noticia.dart';
import '../datos/repositorio.dart';
import '../estado/tablon.dart';
import 'detalle.dart';
import 'formulario.dart';

class Lista extends StatefulWidget {
  final Repositorio repositorio;
  const Lista(this.repositorio, {super.key});
  @override
  State<Lista> createState() => _ListaState();
}

class _ListaState extends State<Lista> {
  late final Tablon tablon;
  final busqueda = TextEditingController();
  @override
  void initState() {
    super.initState();
    tablon = Tablon(widget.repositorio)..cargar();
  }

  @override
  void dispose() {
    busqueda.dispose();
    tablon.dispose();
    super.dispose();
  }

  void limpiar() {
    busqueda.clear();
    tablon.buscar('');
  }

  Future<void> crear() async {
    final nueva = await Navigator.push<Noticia>(
      context,
      MaterialPageRoute(builder: (_) => const Formulario()),
    );
    if (!mounted || nueva == null) return;
    busqueda.clear();
    tablon.publicar(nueva);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Aviso publicado en esta sesión')),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: tablon,
    builder: (context, _) {
      final estado = tablon.estado;
      final listo = estado is Datos || estado is Vacio;
      return Scaffold(
        appBar: AppBar(
          leading: const Icon(Icons.school_outlined, color: Color(0xff80ebcf)),
          title: const Text('Campus Informa'),
          actions: [
            IconButton(
              tooltip: 'Simular error de carga',
              onPressed: listo ? () => tablon.cargar(simularFallo: true) : null,
              icon: const Icon(Icons.science_outlined),
            ),
          ],
        ),
        floatingActionButton: listo
            ? FloatingActionButton.extended(
                backgroundColor: const Color(0xff00665d),
                foregroundColor: Colors.white,
                onPressed: crear,
                icon: const Icon(Icons.add),
                label: const Text('Publicar aviso'),
              )
            : null,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 110),
              children: [
                const Text(
                  'Noticias y avisos',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff102e40),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: busqueda,
                  enabled: listo,
                  onChanged: tablon.buscar,
                  decoration: InputDecoration(
                    hintText: 'Buscar en el campus',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: tablon.consulta.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpiar',
                            onPressed: limpiar,
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                ...switch (estado) {
                  Cargando() => [
                    const LinearProgressIndicator(),
                    const SizedBox(height: 16),
                    const Center(child: Text('Cargando noticias…')),
                  ],
                  Fallo() => [
                    const Center(
                      child: Text('No se pudieron cargar las noticias'),
                    ),
                    TextButton(
                      onPressed: () => tablon.cargar(),
                      child: const Text('Reintentar'),
                    ),
                  ],
                  Vacio() => [
                    const Center(child: Text('No se encontraron noticias')),
                    TextButton(
                      onPressed: limpiar,
                      child: const Text('Limpiar búsqueda'),
                    ),
                  ],
                  Datos(:final noticias) => [
                    for (final n in noticias) _Tarjeta(n, tablon),
                  ],
                },
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _Tarjeta extends StatelessWidget {
  final Noticia noticia;
  final Tablon tablon;
  const _Tarjeta(this.noticia, this.tablon);
  @override
  Widget build(BuildContext context) {
    final n = noticia;
    final (icono, color) = switch (n.categoria) {
      'Becas' => (Icons.school_outlined, const Color(0xff6742ac)),
      'Eventos' => (Icons.event_outlined, const Color(0xffa54911)),
      'Servicios' => (Icons.apartment, const Color(0xff215da5)),
      _ => (Icons.menu_book, const Color(0xff00665d)),
    };
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => Detalle(n, tablon)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icono, color: color, size: 20),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          n.categoria,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(n.dia),
                  _EstadoLectura(n.leida),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                n.titulo,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff102e40),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                n.resumen,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(height: 1.5, color: Color(0xff465967)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstadoLectura extends StatelessWidget {
  final bool leida;
  const _EstadoLectura(this.leida);

  @override
  Widget build(BuildContext context) {
    final color = leida ? const Color(0xff00665d) : const Color(0xff244869);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: leida ? const Color(0xffdef4ee) : const Color(0xffeaf1f9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              leida ? Icons.drafts_outlined : Icons.mail_outline,
              size: 17,
              color: color,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                leida ? 'Leída' : 'Sin leer',
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
