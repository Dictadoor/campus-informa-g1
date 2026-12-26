import 'package:material_ui/material_ui.dart';

import '../modelo/noticia.dart';

class Formulario extends StatefulWidget {
  const Formulario({super.key});
  @override
  State<Formulario> createState() => _FormularioState();
}

class _FormularioState extends State<Formulario> {
  final clave = GlobalKey<FormState>();
  String titulo = '', autor = '', contenido = '', categoria = '';
  void enviar() {
    final formulario = clave.currentState!;
    if (!formulario.validate()) return;
    formulario.save();
    Navigator.pop(
      context,
      Noticia(titulo, categoria, autor, contenido, DateTime.now()),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nuevo aviso')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: clave,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'El aviso estará visible hasta que recargues la aplicación.',
                ),
                const SizedBox(height: 20),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Título'),
                  validator: validarTitulo,
                  onSaved: (v) => titulo = v!.trim(),
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: [
                    for (final c in categorias)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) => categoria = v!,
                  validator: validarCategoria,
                ),
                const SizedBox(height: 18),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Autor o departamento',
                  ),
                  validator: validarAutor,
                  onSaved: (v) => autor = v!.trim(),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    alignLabelWithHint: true,
                  ),
                  validator: validarContenido,
                  onSaved: (v) => contenido = v!.trim(),
                ),
                const SizedBox(height: 20),
                FilledButton(onPressed: enviar, child: const Text('Publicar')),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
