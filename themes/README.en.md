# Kiji style store

Community themes for Kiji (free). Kiji shows them in **Appearance → Themes → Style store** and
downloads them from this folder only when someone opens the store.

## What a theme can contain

A theme is **data only**, never code:

- a base style (`nocturne`, `graphite`, `paper`, `marea`, `recorte`, `consola` or `tocadiscos`);
- its own colors as `#RRGGBB`: `background`, `text`, `muted` and `accent` (required) and
  `surface`, `accent2` and `like` (optional);
- one of the fonts Kiji already includes (`kiji`, `spacegrotesk`, `inter`, `newsreader`,
  `jetbrainsmono` or `system`);
- a short name and author (up to 40 characters; an alias is fine);
- optionally a background image (PNG, JPEG, WebP or GIF, up to 15 MB): then the `.kijitheme` is
  a ZIP with `tema.json` and the image. Without an image it is just the JSON.

Text and secondary gray must have a contrast of 4.5:1 or more on the background and surfaces.
Otherwise Kiji doesn't apply the theme.

## How to propose one

1. In Kiji, build your style and use **Export my style** (or write the JSON by hand, like the
   ones in this folder).
2. Put the file here as `themes/<id>.kijitheme` (`<id>` in lowercase letters, numbers and dashes).
3. Run `dart run tool/themes_catalog.dart` to update `catalog.json`.
4. Open a PR. CI checks every theme (`test/theme_catalog_test.dart`) and someone from the team
   looks at it before merging. Only your own images or freely licensed ones, and nothing that
   isn't suitable for everyone.
