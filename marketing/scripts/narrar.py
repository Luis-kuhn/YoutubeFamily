"""Gera a narração de um vídeo: um MP3 por cena + um JSON com duração e tempo
de cada palavra (para a legenda palavra-a-palavra).

Uso:  .venv/bin/python scripts/narrar.py scripts/falas/v01.json public/v01

O JSON de falas é uma lista de {"id", "voz", "texto"} e, opcionalmente,
"trocas": {"como a voz lê": "como a legenda mostra"} — ex.: a voz lê
"Seif Iutúbi" (grafia fonética), a legenda mostra "SafeYoutube".

As marcas de palavra vêm do próprio edge-tts (WordBoundary): sem Whisper.
"""

import asyncio
import json
import sys
from pathlib import Path

import edge_tts

VOZES = {
    "V1": {"voice": "pt-BR-FranciscaNeural", "rate": "+8%", "pitch": "+0Hz"},
    "V2": {"voice": "pt-BR-ThalitaMultilingualNeural", "rate": "+12%", "pitch": "+25Hz"},
    "V3": {"voice": "pt-BR-AntonioNeural", "rate": "+6%", "pitch": "+0Hz"},
}

TICKS_POR_SEGUNDO = 10_000_000  # edge-tts mede em unidades de 100 ns


async def narrar(fala: dict, destino: Path) -> dict:
    voz = VOZES[fala["voz"]]
    com = edge_tts.Communicate(
        # O padrão é SentenceBoundary; a legenda precisa do tempo de cada palavra.
        # Versões antigas do edge-tts (7.0.x) não têm `boundary` e o serviço
        # recusa com 403 — use a de scripts/requirements.txt.
        fala["texto"], voz["voice"], rate=voz["rate"], pitch=voz["pitch"],
        boundary="WordBoundary",
    )
    audio = bytearray()
    palavras = []
    async for parte in com.stream():
        if parte["type"] == "audio":
            audio.extend(parte["data"])
        elif parte["type"] == "WordBoundary":
            ini = parte["offset"] / TICKS_POR_SEGUNDO
            palavras.append({
                "texto": parte["text"],
                "ini": round(ini, 3),
                "fim": round(ini + parte["duration"] / TICKS_POR_SEGUNDO, 3),
            })
    arquivo = destino / f"{fala['id']}.mp3"
    arquivo.write_bytes(audio)

    # Grafia da legenda: cada troca junta N palavras lidas numa palavra exibida
    # ("Seif Iutúbi" → "SafeYoutube"), do início da primeira ao fim da última.
    for lida, exibida in fala.get("trocas", {}).items():
        alvo = lida.split()
        n = len(alvo)
        i = 0
        achou = False
        while i + n <= len(palavras):
            if [p["texto"] for p in palavras[i:i + n]] == alvo:
                palavras[i:i + n] = [{
                    "texto": exibida, "ini": palavras[i]["ini"], "fim": palavras[i + n - 1]["fim"],
                }]
                achou = True
            i += 1
        if not achou:
            raise SystemExit(f"{fala['id']}: a voz não leu '{lida}': "
                             + " ".join(p["texto"] for p in palavras))
    return {"id": fala["id"], "arquivo": arquivo.name, "palavras": palavras}


async def main() -> None:
    falas = json.loads(Path(sys.argv[1]).read_text())
    destino = Path(sys.argv[2])
    destino.mkdir(parents=True, exist_ok=True)
    saida = [await narrar(f, destino) for f in falas]
    (destino / "narracao.json").write_text(json.dumps(saida, ensure_ascii=False, indent=1))
    for s in saida:
        print(s["id"], s["palavras"][-1]["fim"] if s["palavras"] else 0, "s:",
              " ".join(p["texto"] for p in s["palavras"]))


asyncio.run(main())
