import 'package:material_ui/material_ui.dart';

import 'datos/repositorio.dart';
import 'pantallas/lista.dart';

void main() => runApp(Campus(RepositorioLocal()));

class Campus extends StatelessWidget {
  final Repositorio repositorio;
  const Campus(this.repositorio, {super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Campus Informa',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff00665d),
        primary: const Color(0xff00665d),
      ),
      scaffoldBackgroundColor: const Color(0xfff3f6f7),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xff102e40),
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(),
      ),
    ),
    home: Lista(repositorio),
  );
}
