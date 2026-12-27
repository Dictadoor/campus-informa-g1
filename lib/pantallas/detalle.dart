import 'package:material_ui/material_ui.dart';

import '../estado/tablon.dart';
import '../modelo/noticia.dart';

class Detalle extends StatelessWidget {
  final Noticia noticia;
  final Tablon tablon;
  const Detalle(this.noticia, this.tablon, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detalle del aviso')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              '${noticia.categoria}   •   ${noticia.dia}',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              noticia.titulo,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(noticia.autor),
            const Divider(height: 40),
            SelectableText(
              noticia.contenido,
              style: const TextStyle(fontSize: 18, height: 1.6),
            ),
            const SizedBox(height: 28),
            ListenableBuilder(
              listenable: tablon,
              builder: (context, _) => noticia.leida
                  ? Semantics(
                      liveRegion: true,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Wrap(
                          spacing: 8,
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Icon(Icons.check_circle, color: Color(0xff00665d)),
                            Text(
                              'Marcada como leída',
                              style: TextStyle(
                                color: Color(0xff00665d),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () => tablon.marcarLeida(noticia),
                      icon: const Icon(Icons.drafts_outlined),
                      label: const Text('Marcar como leída'),
                    ),
            ),
          ],
        ),
      ),
    ),
  );
}
