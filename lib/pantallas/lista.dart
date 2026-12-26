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
                    for (final n in noticias) _Tarjeta(n),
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
  const _Tarjeta(this.noticia);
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
          MaterialPageRoute<void>(builder: (_) => Detalle(n)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icono, color: color, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      n.categoria,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(n.dia),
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
                n.contenido,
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
