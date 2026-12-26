import 'package:material_ui/material_ui.dart';

import '../modelo/noticia.dart';

class Detalle extends StatelessWidget {
  final Noticia noticia;
  const Detalle(this.noticia, {super.key});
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
          ],
        ),
      ),
    ),
  );
}
