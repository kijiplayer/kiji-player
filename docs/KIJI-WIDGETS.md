# Kiji Widgets: plan del próximo proyecto

Plan escrito el 29/12/2026. **No hay nada programado todavía.** Es para después de la 1.0.

La idea: que Kiji se vea y se maneje fuera de la app. Tres piezas: una isla dinámica sobre todo el sistema en Android, widgets
en la pantalla de inicio y en la de bloqueo, y un mini reproductor siempre encima en la PC.

## En una mirada

| Pieza | ¿Se puede? | Permiso | Riesgo con las tiendas | Recomendación |
|---|---|---|---|---|
| Widgets de inicio | Sí, ya hay ocho | Ninguno | Ninguno | Mejorarlos primero |
| Widgets de bloqueo | Sí, en Android 16 QPR2 o posterior | Ninguno | Ninguno | Casi gratis: adaptar los que hay |
| Mini reproductor en la PC | Sí, ya existe el modo mini | Ninguno | Ninguno | Segunda ventana |
| Isla flotante en Android | Sí, con límites | «Mostrar sobre otras apps» | Medio | Al final, y apagada de fábrica |

**Decisión que propongo:** que sea **parte de Kiji**, no una app aparte. Las razones están más abajo.

## 1. Isla dinámica sobre todo el sistema (Android)

La isla de la 1.0 solo vive dentro de Kiji. Esta se vería encima de cualquier app mientras hay música.

### Qué permite Android

- **«Mostrar sobre otras apps»** (`SYSTEM_ALERT_WINDOW`). No sale un aviso con «Permitir»: la persona va a una pantalla de los ajustes
  del sistema y lo activa a mano. Antes de mandarla ahí, Kiji tiene que explicar para qué es.
- **El servicio de música que Kiji ya tiene** mantiene viva la isla mientras suena. No hace falta otro servicio. Desde Android 15, una app
  con este permiso solo puede arrancar un servicio en segundo plano si su ventana flotante ya está a la vista
  ([documentación](https://developer.android.com/about/versions/15/behavior-changes-15)). Con la música ya sonando no debería afectar: se comprueba en
  la etapa 0.
- **Accesibilidad: no usarla.** Es la forma en que otras «islas» logran dibujarse encima de la barra de estado. Da acceso a leer toda la pantalla, y
  eso choca con lo que Kiji promete. Además, Google Play exige una declaración y un aviso destacado a quien la usa sin ser una herramienta de
  accesibilidad ([política](https://support.google.com/googleplay/android-developer/answer/10964491)).
- **Leer notificaciones: tampoco.** Solo haría falta para mostrar la música de otras apps. Kiji muestra la suya.

### Lo que no se puede, y hay que decirlo

- **No puede ir dentro de la barra de estado, alrededor de la cámara.** Las ventanas de este permiso quedan por debajo de la barra de estado, que
  además se queda con los toques de esa franja. La isla iría justo debajo, como la de la 1.0.
- **Va a tapar algo de las otras apps.** Dentro de Kiji el contenido le deja lugar; en otra app, no. Por eso: cápsula chica, que se pueda mover,
  que se esconda al deslizarla y que no aparezca en apps de pantalla completa (videos, juegos) ni en horizontal, salvo que se pida.
- **Algunas apps la bloquean** (bancos, pantallas de permisos). Está bien: Kiji no intenta saltarlo.
- **Instalada desde un APK, puede pedir un paso más.** Android 13 y posteriores tienen «ajustes restringidos» para las apps que no vienen de una tienda, y
  según la versión alcanzan a este permiso ([ayuda de Google](https://support.google.com/android/answer/12623953),
  [Android Authority](https://androidauthority.com/android-15-restricted-settings-sideloading-3481098)). La mayoría instala Kiji así: hay que probarlo en
  Android 13, 14, 15 y 16 antes de prometer nada.

### Otra opción: las «actualizaciones en vivo» de Android 16

Android 16 deja que una notificación se muestre como una pastilla en la barra de estado. Sería la isla «oficial» y sin permiso de ventana, pero los
estilos admitidos no incluyen el de reproductor de música, y Google la reserva para cosas con principio y fin, como un viaje o un pedido
([documentación](https://developer.android.com/develop/ui/views/notifications/live-update)). Forzarla sería ir contra sus reglas. Queda descartada, y se
vuelve a mirar en cada versión de Android.

## 2. Widgets de inicio y de bloqueo (Android)

**Inicio.** Kiji ya tiene ocho: Anillo, Ahora suena, Letra, Teatro, Barra, Portada, Controles y Racha (`KijiWidgets.kt`). Lo que falta:

- elegir el estilo y la transparencia de cada uno al agregarlo;
- que se acomoden mejor a tamaños distintos;
- uno de «Sorpréndeme» (con sus filtros) y otro de una playlist fija;
- probar que no gasten batería: no se redibujan con cada segundo de la canción.

**Bloqueo.** Android 16 QPR2 trae los widgets de la pantalla de bloqueo a los teléfonos ([9to5Google](https://9to5google.com/2025/08/20/android-qpr2-lock-screen-widgets/)).
Los de inicio sirven sin rehacerlos, y una app puede sacar los que no quiera con la categoría `not_keyguard`
([preguntas de Google](https://android-developers.googleblog.com/2025/03/widgets-on-lock-screen-faq.html)). Para cada uno hay que decidir:

- Racha, Tu Teatro y Letra muestran algo personal a quien mire el teléfono: fuera del bloqueo de fábrica.
- Reproducir, pausar y pasar de canción funcionan sin desbloquear. Abrir Kiji pide desbloquear, como debe ser.

La notificación de reproducción ya se ve en el bloqueo en todas las versiones. El widget suma, no la reemplaza.

**iPhone (cuando exista Kiji para iOS):** la isla y el bloqueo se hacen con las «Live Activities» de Apple. Es otro proyecto, en Swift.

## 3. Mini reproductor siempre encima (PC)

Ya existe el **modo mini** de la 1.0: la ventana de Kiji se achica a una tarjeta que queda encima. Lo nuevo sería tenerlo **a la vez** que la ventana
grande.

- **Windows:** no pide permisos. Hace falta una segunda ventana que solo dibuje: el reproductor sigue siendo uno. Que recuerde su lugar, se pegue a
  los bordes y no tape la barra de tareas. No se ve sobre juegos en pantalla completa exclusiva.
- **Linux:** con X11 funciona igual. Con **Wayland, una app común no puede quedarse encima por su cuenta**
  ([pedido abierto](https://gitlab.freedesktop.org/wayland/wayland/-/issues/305)). Se puede usar XWayland o decirle a la persona que lo active desde el
  menú de la ventana. Kiji lo tiene que explicar en vez de fallar callado.
- **Botones en la miniatura de la barra de tareas** de Windows: poco trabajo y útil. Va en la misma etapa.

## 4. ¿Parte de Kiji o una app aparte?

| | Parte de Kiji | App aparte, «Kiji Widgets» |
|---|---|---|
| Para la persona | Una instalación, un ajuste | Dos apps, dos actualizaciones |
| Datos | Los tiene ahí mismo | Kiji tendría que pasárselos: más código y más que cuidar |
| Permiso de ventana | Aparece en la lista de Kiji, aunque no se use | Solo en la que lo necesita |
| Tiendas | Si Google Play objeta la isla, se quita de ese sabor | El riesgo queda en la otra app |
| Mantenimiento | Uno | El doble de versiones, firmas y pruebas |

**Conviene que sea parte de Kiji.** Los widgets y el mini ya lo son, y separar la isla obligaría a abrir una puerta entre las dos apps. El único motivo
para separarla sería que una tienda rechace Kiji por el permiso, y eso ya tiene salida: Kiji tiene un sabor para Google Play
(`lib/store_flavor.dart`), que puede salir **sin** la isla y sin el permiso.

Cambiaría de idea si la isla tuviera que mostrar la música de otras apps. Eso pide leer notificaciones, y ese permiso no debe estar en Kiji: ahí sí, app aparte.

## 5. Riesgos con las tiendas

- **Google Play:** «Mostrar sobre otras apps» está permitido, pero pidiéndolo en la pantalla del sistema y solo para lo que la app anuncia. Nunca
  accesibilidad. Por prudencia, la primera versión sale sin la isla en ese sabor.
- **GitHub, Obtainium, SourceForge, itch.io:** no revisan permisos. El obstáculo es el de los «ajustes restringidos».
- **F-Droid y parecidas:** los permisos se ven en la ficha; hay que explicar este en las notas.
- **winget y Scoop:** el mini de la PC no cambia nada.
- **En todas:** un permiso nuevo asusta. Va en las notas de la versión, con una frase que diga para qué es y que está apagado de fábrica.

## 6. Privacidad

Cero datos, igual que el resto de Kiji:

- la isla y los widgets muestran lo que Kiji ya sabe, sin pasar por ningún servidor;
- no leen la pantalla, las notificaciones ni qué app está abierta. Si para esconderse en pantalla completa hiciera falta saber qué app es, no se hace:
  alcanza con el tamaño de la ventana, si Android lo da;
- nada personal en el bloqueo sin que la persona lo pida;
- todo apagado de fábrica. Al apagarlo, se cierra en el momento y Kiji recuerda cómo quitar el permiso.

## 7. Orden de trabajo

Cada etapa se puede publicar sola, y primero en el canal Beta.

| Etapa | Qué | Tamaño | Lista cuando |
|---|---|---|---|
| **0. Prueba corta** | Una cápsula de prueba en Kiji Dev: permiso, toques, batería y «ajustes restringidos» en Android 13 a 16 | Chico | Se sabe si la isla vale la pena. Si no, se deja ahí |
| **1. Widgets de inicio** | Estilo por widget, tamaños, Sorpréndeme y playlist | Medio | Bien en 3 tamaños y los 7 estilos, sin gasto extra medible |
| **2. Bloqueo** | Los que correspondan, y los personales fuera | Chico | Probado en un teléfono con Android 16 QPR2 o posterior |
| **3. Mini en la PC** | Segunda ventana, lugar recordado, botones en la barra de tareas | Medio | Windows y Linux (X11); en Wayland, bien explicado |
| **4. Isla flotante** | Cápsula, abrir, mover, esconder; apagada de fábrica | Grande | 30 minutos de uso real sin cortes y menos de 1 % de batería extra por hora |
| **5. Tiendas** | Sabor de Google Play sin la isla, notas y capturas | Chico | Aprobado donde se publique |

El orden va de lo seguro a lo dudoso. La isla flotante es lo más vistoso, pero también lo único que pide un permiso y que puede molestar en otras apps:
por eso se prueba primero en chico y se termina al final.

### Lo que se reutiliza

- `lib/widgets/music_island.dart`: la forma y los estados. Sobre el sistema hay que dibujarla en Kotlin: un motor de Flutter encendido solo para una
  cápsula gasta demasiada memoria.
- `KijiWidgets.kt` y `home_widgets.dart`: cómo llegan la canción, la portada y los colores a los widgets.
- `lib/features/desktop/mini_mode.dart`: la tarjeta del modo mini.

### Por comprobar en la etapa 0

1. Que la barra de estado se quede con los toques también en Samsung, Xiaomi y Motorola.
2. Si el permiso de ventana cae en los «ajustes restringidos» en cada versión, instalando con Obtainium y con el instalador del sistema.
3. Qué dicen hoy las políticas de Google Play: cambian seguido.
