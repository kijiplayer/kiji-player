# Tienda de estilos de Kiji

Temas de la comunidad para Kiji (gratis). Kiji los muestra en **Apariencia → Temas → Tienda de
estilos** y los baja de esta carpeta solo cuando alguien abre la tienda.

## Qué puede llevar un tema

Un tema es **solo datos**, nunca código:

- un estilo base (`nocturne`, `graphite`, `paper`, `marea`, `recorte`, `consola` o `tocadiscos`);
- colores propios en `#RRGGBB`: `background`, `text`, `muted` y `accent` (obligatorios) y
  `surface`, `accent2` y `like` (opcionales);
- una de las fuentes que ya trae Kiji (`kiji`, `spacegrotesk`, `inter`, `newsreader`,
  `jetbrainsmono` o `system`);
- un nombre y un autor cortos (hasta 40 caracteres; puede ser un alias);
- si quieres, una imagen de fondo (PNG, JPEG, WebP o GIF, hasta 15 MB): entonces el
  `.kijitheme` es un ZIP con `tema.json` y la imagen. Sin imagen es el JSON solo.

El texto y el gris secundario tienen que leerse con un contraste de 4,5:1 o más sobre el fondo y
las superficies. Si no, Kiji no aplica el tema.

## Cómo proponer uno

1. En Kiji, arma tu estilo y usa **Exportar mi estilo** (o escribe el JSON a mano, como los de
   esta carpeta).
2. Pon el archivo aquí como `themes/<id>.kijitheme` (`<id>` en minúsculas, números y guiones).
3. Corre `dart run tool/themes_catalog.dart` para actualizar `catalog.json`.
4. Abre un PR. El CI revisa cada tema (`test/theme_catalog_test.dart`) y alguien del equipo lo
   mira antes de unirlo. Solo imágenes propias o con licencia libre, y nada que no sea apto para
   todo público.
