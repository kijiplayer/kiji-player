"""Mide el sonido 8D de Windows en la salida del sistema (pruebas en la nube, con placa de sonido virtual).

  python tool/qa_ocho_d.py grabar grabacion.npz alto.txt   (graba hasta que aparezca alto.txt)
  python tool/qa_ocho_d.py medir grabacion.npz fases.json  (sale con 1 si algo no cumple)

Necesita `pip install soundcard numpy`. Lo que suena es un tono inventado (integration_test/ocho_d_test.dart).
"""
import json
import os
import sys
import time

import numpy as np

RATE = 48000
BLOCK = 960  # 20 ms


def grabar(salida, alto):
    import soundcard as sc
    altavoz = sc.default_speaker()
    print('salida:', altavoz.name)
    micro = sc.get_microphone(str(altavoz.id), include_loopback=True)
    bloques, tiempos = [], []
    with micro.recorder(samplerate=RATE, channels=2, blocksize=BLOCK) as r:
        while not os.path.exists(alto):
            bloques.append(r.record(numframes=BLOCK).astype(np.float32))
            tiempos.append(time.time())
    np.savez_compressed(salida, audio=np.stack(bloques), t=np.array(tiempos))
    print('bloques:', len(bloques))


def db(x):
    return 20 * np.log10(np.maximum(x, 1e-7))


def medir(entrada, fases):
    d = np.load(entrada)
    audio, t = d['audio'], d['t']
    marcas = json.load(open(fases, encoding='utf-8'))
    fallas = []

    def exigir(ok, texto):
        print(('  bien: ' if ok else '  FALLA: ') + texto)
        if not ok:
            fallas.append(texto)

    # Ruido fuera del tono (chasquidos): lo que queda por encima de 2 kHz.
    espectro = np.abs(np.fft.rfft(audio * np.hanning(BLOCK)[None, :, None], axis=1))
    chasquido = np.sqrt((espectro[:, 40:, :] ** 2).sum(axis=(1, 2))) / BLOCK
    nivel = np.sqrt((audio ** 2).mean(axis=1))  # por bloque y oído
    base = None
    for a, b in zip(marcas, marcas[1:]):
        # Medio segundo de margen: el sonido grabado va un poco atrás del reloj.
        m = (t > a['t'] + 0.7) & (t < b['t'] - 0.1)
        if a['fase'] == 'despues':
            m &= t < b['t'] - 1.6  # lo último de esta parte es prender y apagar rápido
        if a['fase'] == 'parejo':
            m &= t < b['t'] - 1.9
        izq, der = db(nivel[m, 0]), db(nivel[m, 1])
        print(f"{a['fase']}: {m.sum()} bloques, izquierdo {izq.min():.1f} a {izq.max():.1f} dB, "
              f"derecho {der.min():.1f} a {der.max():.1f} dB, chasquidos {db(chasquido[m].max()):.1f} dB")
        if a['fase'] == 'antes':
            base = float(np.median(izq))
            ruido = float(chasquido[m].max())
            exigir(base > -60, 'hay sonido')
        if a['fase'] == '8d':
            exigir(izq.max() - izq.min() > 10 and der.max() - der.min() > 10, 'cada oído sube y baja más de 10 dB')
            exigir(max(izq.max(), der.max()) < base + 0.5, 'nunca sube del nivel normal')
            exigir(min(izq.min(), der.min()) > base - 18, 'ningún oído se queda mudo (sin cortes)')
            exigir(np.corrcoef(izq, der)[0, 1] < 0, 'los oídos se turnan')
            # La vuelta de 8 s: cuántas veces cruza de un lado al otro (dos por vuelta).
            lado = np.sign(np.convolve(izq - der, np.ones(15) / 15, 'same'))
            cruces = int((np.diff(lado[lado != 0]) != 0).sum())
            exigir(4 <= cruces <= 8, f'{cruces} cambios de lado en 24 s (unas 3 vueltas)')
            exigir(np.abs(np.diff(izq)).max() < 3 and np.abs(np.diff(der)).max() < 3, 'cambia suave, sin saltos')
            exigir(chasquido[m].max() < max(ruido * 4, 10 ** (-70 / 20)), 'sin chasquidos')
        else:
            exigir(np.abs(izq - der).max() < 0.2, 'los dos oídos iguales')
            exigir(abs(np.median(izq) - base) < (4 if a['fase'] == 'cerrado' else 0.3), 'con el volumen de siempre')
    if fallas:
        sys.exit(f'{len(fallas)} fallas')


if __name__ == '__main__':
    {'grabar': grabar, 'medir': medir}[sys.argv[1]](sys.argv[2], sys.argv[3])
