# Campus Informa
MVP de noticias universitarias del G1. Requiere Flutter 3.50.4 con Dart 3.14.4 y Chrome.

Desde esta carpeta ejecuta en orden:

    flutter pub get
    flutter analyze
    flutter test -r expanded
    flutter run -d chrome

Para compilar la web desde la raíz del dominio usa flutter build web --no-web-resources-cdn. Sirve build/web mediante HTTP.

## Demostración
1. Observa la carga. Busca biblioteca, abre el resultado y vuelve.
2. Busca zzz y pulsa Limpiar búsqueda.
3. Pulsa el matraz de la barra superior para simular un fallo y después Reintentar.
4. Abre Publicar aviso y pulsa Publicar sin datos. Completa los cuatro campos y publica.
5. Abre el nuevo aviso. Se conserva al reintentar y se descarta al recargar la aplicación.

Los datos y las fechas son simulados. El filtro busca texto en el título, la categoría, el autor y el contenido, sin distinguir mayúsculas. El retardo de 750 ms permite observar la carga.

Demo pública en https://dictadoor.github.io/campus-informa-g1/
Para GitHub Pages compila con flutter build web --base-href /campus-informa-g1/ --no-web-resources-cdn y publica el contenido de build/web en gh-pages.
