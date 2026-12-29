# Rendimiento: 0.9.0 contra 1.0

## Windows (22/12/2026)

Medido con `tool/medir_main.dart` en compilación *profile*, en la misma PC y una versión después de la otra: 3000 canciones
inventadas, carpeta de datos temporal, tres vueltas después de una de preparación. Cada número es el promedio de las tres.

| | 0.9.0 | 1.0 |
|---|---|---|
| Ventana a la vista | 552 ms | 536 ms |
| Primer cuadro | 361 ms | 325 ms |
| Quieta en Inicio: CPU de un núcleo | 40 % | 1 % |
| Quieta en Inicio: memoria privada | 392 MB | 316 MB |
| Deslizando Inicio: CPU | 30 % | 21 % |
| Deslizando Inicio: memoria | 399 MB | 357 MB |
| Deslizando Inicio: cuadros de más de 16 ms | 0 | **2 a 3** |
| Deslizando 3000 canciones: CPU | 17 % | 16 % |
| Deslizando 3000 canciones: memoria | 446 MB | 450 MB |
| Sonando, con el reproductor abierto: CPU | 47 % | 41 % |
| Sonando: memoria | 448 MB | 449 MB |

**Mejor:** quieta, Kiji 1.0 deja de dibujar (0 cuadros; la 0.9.0 dibujaba todo el tiempo).

**Peor:** al deslizar Inicio por primera vez hay 2 o 3 cuadros de unos 30 ms. Inicio tiene ahora más secciones; la causa
exacta no está confirmada (probablemente, dibujar cada sección por primera vez). El resto del deslizamiento va bien.

El teléfono no está medido todavía; Android, abajo, en un emulador.

## Android (emulador, 29/12/2026)

Release contra release (x86_64) en el mismo emulador de Android 14, sin ventana y con la GPU de la PC, alternando las versiones. Cada vuelta instala
desde cero con los mismos ajustes, la misma cola y tres canciones locales. Cuatro vueltas de la 0.9.0 y tres de la 1.0 (deslizar: tres de cada una);
el arranque, 25 veces cada una.

| | 0.9.0 | 1.0 |
|---|---|---|
| Arranque en frío (mediana) | 846 ms | 891 ms |
| Arranque en frío (de menor a mayor) | 804 a 1112 ms | 851 a 978 ms |
| Quieta en Inicio: CPU de un núcleo | 0,1 a 0,2 % (una vuelta, 3,1 %) | 0,1 a 0,2 % |
| Quieta en Inicio: memoria | 256 MB | 272 MB |
| Después de deslizar Inicio: memoria | 200 MB | 201 MB |
| Deslizando Inicio: cuadros atrasados (más de 18 ms) | 3,4 % | 3,1 % |
| Deslizando Inicio: cuadros de más de 33 ms, por vuelta | 0 a 3 | 2 a 4 |
| Sonando, con el reproductor abierto: CPU | 48 % | **39 %** |
| Sonando: memoria | 207 MB | 209 MB |
| Tamaño del APK (arm64) | 36,0 MB | 37,5 MB |

**Mejor:** con música y el reproductor abierto, la 1.0 usa cerca de un quinto menos de CPU.

**Peor:** abre unos 45 ms más tarde y ocupa 16 MB más en Inicio. Lo primero probablemente se debe a que la primera imagen ahora espera a los ajustes
(para no mostrar antes el estilo de fábrica); no está medido por separado.

En las vueltas, un arranque de la 1.0 tardó 2,9 s. No se repitió en los 25 siguientes. Un emulador sirve para comparar las dos versiones, no para
saber cuánto tardan en un teléfono.

**Por qué se cerraba el emulador con la 0.9.0:** no era Kiji. El programa del emulador (37.1) se cae solo al dibujar por software
(`-gpu swiftshader_indirect`), y en la nube le pasó también con la 1.0. Aquí se usa `-gpu host`; en la nube, `-gpu swangle_indirect`.

## Repetirlo en Windows

    flutter build windows --profile -t tool/medir_main.dart
    # Correr build\windows\x64\runner\Profile\kiji_player.exe con KIJI_PRUEBAS=1 y KIJI_MEDIR=<carpeta temporal>.
    # Deja los tiempos en <carpeta>\medir.log; la memoria y la CPU se leen del proceso.
    # Al terminar, volver a compilar sin `-t`: ese ejecutable no es la Kiji normal.
