"""O ouvido de quem não tem ouvido: mede o que dá para medir numa música.

Da partitura: notas longas que raspam no acorde ou em outra voz, notas fora do instrumento, melodia que se repete demais ou pula demais.
Do som: volume (LUFS), dinâmica, quanto a melodia fica à frente do resto, equilíbrio de grave e agudo, o que some em mono, emenda do laço, trechos mortos.
O que nada disso diz: se é bonito, se gruda, se combina com a cena. Isso é do Pedro.
"""
import numpy as np
import partitura as Q
from partitura import SR, lufs, pesar, blocos
from instrumentos import P
LIGA = {"una", "cinco", "treze", "quatro", "aperto", "perigo"} # camadas que o jogo acende: quase nunca duas juntas
NOME = "dó dó# ré mib mi fá fá# sol láb lá sib si".split()
# quanto cada faixa costuma ter numa mistura agradável, em dB relativos ao total (média de música popular acústica), e a folga aceita
FAIXAS = [("grave", 40, 120, -8, 7), ("corpo", 120, 400, -5, 5), ("meio", 400, 2000, -5.5, 5), ("presença", 2000, 6000, -14, 7), ("brilho", 6000, 14000, -22, 9)]


def escrita(p):
    """→ lista de avisos da partitura"""
    av = []; longas = []
    for v in p.vozes:
        if v["inst"] in P: continue
        larg = p.tempos * v["passos"]; evs = p.notas(v); comps = p.compassos; mel = not v["rel"]
        if mel and v["cam"] == "melodia" and v["vol"] >= -3:
            alt = [max(e[2]) for e in evs]; sal = np.abs(np.diff(alt)); gr = max(1, len(sal))
            if (sal > 12).sum() > 2: av.append(f"{v['inst']} {v['onde']}: {(sal > 12).sum()} saltos maiores que oitava")
            if len(alt) > 12 and (sal == 0).sum() / gr > .45: av.append(f"{v['inst']} {v['onde']}: {100 * (sal == 0).sum() / gr:.0f}% de notas repetidas")
            if len(alt) > 12 and max(alt) - min(alt) < 7: av.append(f"{v['inst']} {v['onde']}: melodia presa em {max(alt) - min(alt)} semitons")
        for ie, (pos, dur, alts, marcas, s, _) in enumerate(evs):
            c = int(pos // larg); k = (pos % larg) / larg; ac = comps[c][2]; a = Q.acorde(ac[int(k * len(ac))], p.escala); tons = {(p.tom + a[0] + d) % 12 for d in (0, a[1], a[2])}; seg = dur / v["passos"]
            tempo = (pos % larg) / v["passos"]
            if mel and seg >= 1 and abs(tempo - round(tempo)) < .01:
                seg2 = evs[ie + 1] if ie + 1 < len(evs) else None; resolve = seg2 and seg2[0] == pos + dur and 1 <= max(alts) - max(seg2[2]) <= 2 # retardo: a nota espera e desce para o acorde
                for h in alts if not resolve else []:
                    if h % 12 not in tons and ((h - 1) % 12 in tons) and seg >= 1.5: av.append(f"{v['inst']} {s} c{comps[c][1] + 1} t{tempo + 1:g}: {NOME[h % 12]} segurado raspa no acorde {'/'.join(ac)}")
            for h in alts: longas.append((pos / v["passos"], (pos + dur) / v["passos"], h, v, s, comps[c][1] + 1))
    # duas vozes a um semitom (ou nona menor, ou sétima maior no grave) por mais de um tempo
    longas.sort(key=lambda e: e[0]); vistos = set()
    for i, a in enumerate(longas):
        for b in longas[i + 1:]:
            if b[0] >= a[1] - .99: break
            if a[3] is b[3] or a[3]["cam"] != b[3]["cam"] and "perigo" in (a[3]["cam"], b[3]["cam"]): continue
            d = abs(a[2] - b[2]); junto = min(a[1], b[1]) - b[0]; fundo = a[3]["rel"] or b[3]["rel"]
            if a[3]["cam"] in LIGA and b[3]["cam"] in LIGA: continue
            if junto >= (2 if fundo else 1) and (d in (1, 13) or d == 11 and min(a[2], b[2]) < 55):
                ch = (a[3]["inst"], b[3]["inst"], a[4], a[5])
                if ch not in vistos: vistos.add(ch); av.append(f"{a[3]['inst']} × {b[3]['inst']} {a[4]} c{a[5]}: {NOME[a[2] % 12]} com {NOME[b[2] % 12]} por {junto:g} tempo(s)")
    return av


def som(p, cams):
    av = []; tudo = sum(cams.values()); fixas = {c: x for c, x in cams.items() if c in ("base", "melodia", "ritmo")} or cams; mix = sum(fixas.values()); L = lufs(mix); m = {"lufs": L, "pico": 20 * np.log10(np.abs(tudo).max())}
    b = blocos(mix, .4); vivo = b[b > L - 25]; m["dinamica"] = float(np.percentile(vivo, 95) - np.percentile(vivo, 10)); m["morto"] = float((b < L - 25).mean())
    if "melodia" in fixas and len(fixas) > 1:
        me, re = blocos(fixas["melodia"], .2), blocos(sum(x for c, x in fixas.items() if c != "melodia"), .2); k = me > np.percentile(me, 95) - 14; m["frente"] = float(np.median(me[k] - re[k])); m["canta"] = float(k.mean())
        if m["frente"] < -3.5: av.append(f"melodia escondida ({m['frente']:+.1f} dB contra o resto)")
        if m["frente"] > 9: av.append(f"melodia sozinha demais ({m['frente']:+.1f} dB)")
    X = np.abs(np.fft.rfft(mix.mean(1))) ** 2; f = np.fft.rfftfreq(len(mix), 1 / SR); tot = X[(f > 40) & (f < 14000)].sum(); m["faixas"] = []
    for nome, lo, hi, al, folga in FAIXAS:
        q = 10 * np.log10(X[(f >= lo) & (f < hi)].sum() / tot + 1e-9); m["faixas"].append(round(float(q), 1))
        calma = 8 if p.alvo < -18 and nome in ("grave", "brilho") else 0
        if q > al + folga or q < al - folga - calma: av.append(f"{nome}: {q:.0f} dB (esperado perto de {al})")
    mono = 10 * np.log10((mix.mean(1) ** 2).mean() / ((mix ** 2).mean() + 1e-12)); m["mono"] = float(mono)
    if mono < -3: av.append(f"some em mono ({mono:.1f} dB)")
    if p.laco:
        d = np.abs(np.diff(mix, axis=0)).max(1); em = np.abs(mix[0] - mix[-1]).max() / (np.percentile(d, 99.9) + 1e-9); m["emenda"] = float(em)
        if em > 2: av.append(f"estalo na emenda ({em:.1f}×)")
    # quanto do som cai nas notas da escala
    Y = X; ok = (f > 110) & (f < 1800); h = np.round(69 + 12 * np.log2(np.maximum(f, 1) / 440)).astype(int) % 12; ch = np.bincount(h[ok], Y[ok], 12); esc = [(p.tom + e) % 12 for e in p.escala]; m["na_escala"] = float(ch[esc].sum() / ch.sum())
    if m["na_escala"] < .8: av.append(f"só {100 * m['na_escala']:.0f}% do som está na escala")
    if m["dinamica"] < 2 and p.dura > 40: av.append("sem dinâmica: tudo no mesmo volume")
    return m, av


def relato(p, cams, med):
    m, av = som(p, cams); av = escrita(p) + sorted(set(p.avisos)) + av
    if med["reduz"] > 6: av.append(f"limitador segurando {med['reduz']:.0f} dB")
    diz = f"{p.nome}: {p.dura:.0f}s {'+'.join(cams)} | {m['lufs']:.1f} LUFS, pico {m['pico']:.1f}, dinâmica {m['dinamica']:.1f}, melodia {m.get('frente', 0):+.1f}, faixas {m['faixas']}, escala {100 * m['na_escala']:.0f}%"
    return diz + "".join("\n    ! " + a for a in av), m
