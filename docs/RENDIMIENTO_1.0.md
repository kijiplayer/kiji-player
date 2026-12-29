# Rendimiento: 0.9.0 contra 1.0 (Windows, 22/12/2026)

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

@@ANDROID@@

## Repetirlo

    flutter build windows --profile -t tool/medir_main.dart
    # Correr build\windows\x64\runner\Profile\kiji_player.exe con KIJI_PRUEBAS=1 y KIJI_MEDIR=<carpeta temporal>.
    # Deja los tiempos en <carpeta>\medir.log; la memoria y la CPU se leen del proceso.
    # Al terminar, volver a compilar sin `-t`: ese ejecutable no es la Kiji normal.
