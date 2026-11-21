"""Efeitos sonoros e trilhas PROVISÓRIAS, sintetizados do zero (só stdlib).

Servem para o piloto ter som sem baixar nada de terceiros. Para publicar,
troque as trilhas por faixas licenciadas do perfil da §7 do guia
(mesmo BPM, mesmos nomes de arquivo) — os efeitos podem ficar.

Uso:  python3 scripts/sintetizar_audio.py   →  public/sfx/*.wav, public/musica/*.wav
"""

import math
import random
import struct
import wave
from pathlib import Path

SR = 48_000
random.seed(7)  # mesma saída a cada execução
RAIZ = Path(__file__).resolve().parent.parent / "public"


def silencio(seg: float) -> list[float]:
    return [0.0] * int(seg * SR)


def mixar(destino: list[float], som: list[float], em: float, ganho: float = 1.0) -> None:
    i0 = int(em * SR)
    for i, v in enumerate(som):
        j = i0 + i
        if j >= len(destino):
            break
        destino[j] += v * ganho


def salvar(nome: str, amostras: list[float], pico: float = 0.89) -> None:
    m = max(1e-9, max(abs(v) for v in amostras))
    k = pico / m
    caminho = RAIZ / nome
    caminho.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(caminho), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, v * k)) * 32767)) for v in amostras))
    print(f"{nome}: {len(amostras) / SR:.2f} s")


def nota(n: str) -> float:
    """'A2', 'C#4' → Hz."""
    nomes = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}
    semi = nomes[n[0]] + (1 if "#" in n else 0) + (int(n[-1]) - 4) * 12
    return 440.0 * 2 ** (semi / 12)


def passa_baixa(x: list[float], a: float) -> list[float]:
    y, s = [], 0.0
    for v in x:
        s += a * (v - s)
        y.append(s)
    return y


# ---------- timbres ----------

def pluck(freq: float, dur: float, decay: float = 0.996, brilho: float = 1.0) -> list[float]:
    """Karplus-Strong: corda pinçada (pizzicato, ukulele)."""
    n = max(2, int(SR / freq))
    buf = [random.uniform(-1, 1) for _ in range(n)]
    if brilho < 1:
        buf = passa_baixa(buf, brilho)
    out = []
    for i in range(int(dur * SR)):
        k = i % n
        v = buf[k]
        buf[k] = decay * 0.5 * (v + buf[(k + 1) % n])
        out.append(v)
    ataque = int(0.003 * SR)
    for i in range(min(ataque, len(out))):
        out[i] *= i / ataque
    return out


def glock(freq: float, dur: float = 0.9) -> list[float]:
    """Metalofone: parciais de barra (1, 2.76, 5.4) com decaimento."""
    out = []
    for i in range(int(dur * SR)):
        t = i / SR
        out.append(
            math.sin(2 * math.pi * freq * t) * math.exp(-t * 4.5)
            + 0.35 * math.sin(2 * math.pi * freq * 2.76 * t) * math.exp(-t * 9)
            + 0.12 * math.sin(2 * math.pi * freq * 5.4 * t) * math.exp(-t * 16)
        )
    return out


def ruido(dur: float) -> list[float]:
    return [random.uniform(-1, 1) for _ in range(int(dur * SR))]


def envelope(x: list[float], ataque: float, queda: float) -> list[float]:
    a = max(1, int(ataque * SR))
    return [v * (i / a if i < a else math.exp(-(i - a) / SR / queda)) for i, v in enumerate(x)]


def palma() -> list[float]:
    out = silencio(0.25)
    for atraso in (0.0, 0.011, 0.023):
        burst = envelope(ruido(0.2), 0.001, 0.03 if atraso < 0.02 else 0.07)
        # tira o grave: palma é ruído médio-agudo
        grave = passa_baixa(burst, 0.08)
        mixar(out, [b - g for b, g in zip(burst, grave)], atraso)
    return out


def clique(freq: float, dur: float = 0.03) -> list[float]:
    out = []
    for i in range(int(dur * SR)):
        t = i / SR
        out.append((math.sin(2 * math.pi * freq * t) + 0.5 * random.uniform(-1, 1)) * math.exp(-t * 180))
    return out


# ---------- efeitos ----------

def sfx() -> None:
    def varredura(f0, f1, dur, queda):
        out, fase = [], 0.0
        for i in range(int(dur * SR)):
            t = i / SR
            f = f0 * (f1 / f0) ** (t / dur)
            fase += 2 * math.pi * f / SR
            out.append(math.sin(fase) * math.exp(-t / queda))
        return out

    salvar("sfx/pop.wav", varredura(620, 180, 0.12, 0.035))
    grave = varredura(260, 70, 0.22, 0.06)
    mixar(grave, envelope(passa_baixa(ruido(0.05), 0.2), 0.001, 0.01), 0, 0.6)
    salvar("sfx/pop-grave.wav", grave)
    salvar("sfx/tap.wav", clique(1400, 0.05))
    salvar("sfx/tique.wav", clique(3200, 0.025))
    salvar("sfx/toque.wav", clique(2100, 0.03))  # o "taque" do tique-taque

    ding = silencio(1.4)
    for f, g in ((1568, 1.0), (3136, 0.3), (2349, 0.4)):
        mixar(ding, [math.sin(2 * math.pi * f * i / SR) * math.exp(-i / SR * 3) for i in range(int(1.4 * SR))], 0, g)
    salvar("sfx/ding.wav", ding)

    plim = silencio(1.3)
    for k, n in enumerate(("C6", "E6", "G6", "C7")):
        mixar(plim, glock(nota(n), 1.0), k * 0.06, 0.8)
    salvar("sfx/plim-estrela.wav", plim)

    # Disco arranhando: dente-de-serra com o tom indo e voltando + chiado.
    arr, fase = [], 0.0
    dur = 0.45
    for i in range(int(dur * SR)):
        t = i / SR
        f = 180 + 700 * abs(math.sin(math.pi * t / dur * 2.2)) ** 1.5
        fase += f / SR
        serra = 2 * (fase % 1) - 1
        arr.append((0.6 * serra + 0.4 * random.uniform(-1, 1)) * (1 - t / dur) ** 0.6)
    salvar("sfx/disco-arranhando.wav", passa_baixa(arr, 0.35))

    w = ruido(0.5)
    out, s = [], 0.0
    for i, v in enumerate(w):
        t = i / len(w)
        a = 0.02 + 0.25 * math.sin(math.pi * t)
        s += a * (v - s)
        out.append(s * math.sin(math.pi * t))
    salvar("sfx/whoosh.wav", out)


# ---------- trilhas ----------

def m3_suspense(seg: float = 14.0, bpm: float = 92) -> None:
    """M3 — suspense de comédia: pizzicato em lá menor + tique-taque."""
    out = silencio(seg)
    b = 60 / bpm
    baixo = ["A2", None, "E3", None, "A2", "C3", "B2", None,
             "G2", None, "D3", None, "G2", "B2", "A2", None,
             "F2", None, "C3", None, "F2", "A2", "G#2", None,
             "E2", None, "B2", None, "E3", "D3", "B2", None]
    melodia = [("E4", 0), ("C4", 1), ("D4", 2), ("B3", 3), ("C4", 3.5)]
    t, i = 0.0, 0
    while t < seg - 0.5:
        n = baixo[i % len(baixo)]
        if n:
            mixar(out, pluck(nota(n), 0.5, decay=0.985, brilho=0.6), t, 0.9)
        if i % 2 == 0:  # tique-taque no tempo
            mixar(out, clique(3200 if (i // 2) % 2 == 0 else 2100, 0.025), t, 0.25)
        compasso = i // 8
        if i % 8 == 0 and compasso % 2 == 1:
            for nm, off in melodia:
                mixar(out, pluck(nota(nm), 0.35, decay=0.98, brilho=0.8), t + off * b, 0.45)
        t += b / 2
        i += 1
    salvar("musica/m3.wav", out)


def m1_alegre(seg: float = 10.5, bpm: float = 116) -> None:
    """M1 — alegre: ukulele em C–G–Am–F, metalofone e palmas."""
    out = silencio(seg)
    b = 60 / bpm
    acordes = [["G4", "C4", "E4", "A4"], ["G4", "D4", "G4", "B4"],
               ["A4", "C4", "E4", "A4"], ["A4", "C4", "F4", "A4"]]
    ritmo = [0, 1, 1.5, 2.5, 3]          # batida de ukulele: baixo-baixo-cima-cima-baixo
    melodia = [["E5", "G5", "C6", "B5"], ["D5", "G5", "B5", "A5"],
               ["C5", "E5", "A5", "G5"], ["A5", "G5", "F5", "C6"]]
    compasso = 0
    t0 = 0.0
    while t0 < seg - 0.5:
        ac = acordes[compasso % 4]
        for k, r in enumerate(ritmo):
            ordem = ac if k % 2 == 0 else list(reversed(ac))
            for j, n in enumerate(ordem):
                mixar(out, pluck(nota(n), 0.7, decay=0.993, brilho=0.9), t0 + r * b + j * 0.012, 0.35)
        for k, n in enumerate(melodia[compasso % 4]):
            mixar(out, glock(nota(n)), t0 + k * b, 0.22)
        for r in (1, 3):
            mixar(out, palma(), t0 + r * b, 0.35)
        mixar(out, pluck(nota(ac[1][0] + "2"), 1.0, decay=0.995, brilho=0.4), t0, 0.7)
        t0 += 4 * b
        compasso += 1
    # fim suave
    n = len(out)
    for i in range(int(0.6 * SR)):
        out[n - 1 - i] *= i / (0.6 * SR)
    salvar("musica/m1.wav", out)


if __name__ == "__main__":
    sfx()
    m3_suspense()
    m1_alegre()
