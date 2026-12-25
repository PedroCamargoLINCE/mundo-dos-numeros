#!/usr/bin/env python3
"""Grava as músicas do jogo em jogo/som/ e mede cada uma.

    python3 ferramentas/musica/tocar.py              tudo
    python3 ferramentas/musica/tocar.py vila luta    só essas
    python3 ferramentas/musica/tocar.py -m vila      só mede, não grava
    python3 ferramentas/musica/tocar.py -e       só confere as partituras, sem som (um segundo)
    python3 ferramentas/musica/tocar.py -o /tmp/x vila   grava a mistura inteira noutro lugar, para ouvir
"""
import os; os.environ.setdefault("OMP_NUM_THREADS", "1"); os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")  # noqa: E702
import importlib, json, subprocess, sys
from concurrent.futures import ProcessPoolExecutor, as_completed
from pathlib import Path
import numpy as np
import partitura as Q, ouvir
AQUI = Path(__file__).resolve().parent; SAIDA = AQUI.parent.parent / "jogo" / "som"; PECAS = {}; LUGAR = {}


def carregar():
    sys.path.insert(0, str(AQUI / "pecas"))
    for a in sorted((AQUI / "pecas").glob("*.py")):
        m = importlib.import_module(a.stem)
        for n, f in vars(m).items():
            if callable(f) and getattr(f, "__module__", "") == a.stem and not n.startswith("_"):
                if n in PECAS: raise SystemExit(f"duas músicas com o nome {n}")
                PECAS[n] = f; LUGAR[n] = a.stem


def gravar(nome, x, q=4):
    r = np.random.default_rng(1); y = np.clip(x * 32767 + r.uniform(-.5, .5, x.shape) + r.uniform(-.5, .5, x.shape), -32768, 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", "44100", "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", str(q), "-map_metadata", "-1", "-bitexact", str(nome)], input=y, check=True)


def fazer(nome, so_medir, fora):
    carregar() if not PECAS else None; p = PECAS[nome](); cams, med = p.render(); diz, m = ouvir.relato(p, cams, med); ficha = p.ficha(); ficha["camadas"] = list(cams)
    if fora: gravar(Path(fora) / f"{nome}.ogg", sum(cams.values()), 6)
    elif not so_medir:
        for c, x in cams.items(): gravar(SAIDA / (f"m_{nome}.ogg" if len(cams) == 1 else f"m_{nome}__{c}.ogg"), x)
    return nome, ficha, diz


def main():
    a = sys.argv[1:]; medir = "-m" in a; fora = None
    if "-o" in a: i = a.index("-o"); fora = a[i + 1]; del a[i:i + 2]; Path(fora).mkdir(parents=True, exist_ok=True)
    carregar(); nomes = [x for x in a if x not in ("-m", "-e")]; nomes = [n for x in nomes for n in ([x] if x in PECAS else [k for k in PECAS if LUGAR[k] == x])] or list(PECAS); fichas = {}
    if "-e" in a: # só a partitura, sem som: rápido
        for n in nomes:
            try:
                p = PECAS[n]()
                for v in p.vozes:
                    e = p.notas(v)
                    if not e: raise ValueError(f"{v['inst']} em {v['onde']!r} não toca nada")
                    if v["inst"] in Q.P and {q[5] for q in e} - set(Q.P[v["inst"]][3]): raise ValueError(f"{v['inst']}: batida desconhecida {({q[5] for q in e} - set(Q.P[v['inst']][3]))}")
                    if v["inst"] in Q.I:
                        lo, hi = Q.I[v["inst"]][7]; f = {h for q in e for h in q[2] if not lo <= h <= hi}
                        if f: print(f"{n}/{v['inst']} {v['onde']}: fora do alcance {sorted(f)} de {lo}-{hi}")
                print(f"{n}: {p.dura:.0f}s, {len(p.vozes)} vozes", *ouvir.escrita(p), sep="\n    ! ")
            except ValueError as e: print("ERRO", n, e)
        return
    with ProcessPoolExecutor(4) as ex:
        for f in as_completed([ex.submit(fazer, n, medir, fora) for n in nomes]):
            n, fi, diz = f.result(); fichas[n] = fi; print(diz, flush=True)
    if medir or fora: return
    arq = SAIDA / "partituras.json"; t = json.loads(arq.read_text()) if arq.exists() else {}; t.update(fichas); t = {k: t[k] for k in sorted(t) if k in PECAS}
    arq.write_text("{\n" + ",\n".join(f"{json.dumps(k)}: {json.dumps(v, separators=(',', ':'))}" for k, v in t.items()) + "\n}\n")
    for n in nomes: # camada que deixou de existir
        certos = {f"m_{n}.ogg"} if len(fichas[n]["camadas"]) == 1 else {f"m_{n}__{c}.ogg" for c in fichas[n]["camadas"]}
        for q in [SAIDA / f"m_{n}.ogg", *SAIDA.glob(f"m_{n}__*.ogg")]:
            if q.name not in certos:
                for z in (q, Path(str(q) + ".import")): z.unlink(missing_ok=True)


if __name__ == "__main__": main()
