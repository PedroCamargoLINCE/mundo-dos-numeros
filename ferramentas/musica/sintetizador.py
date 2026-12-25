"""Toca instrumentos gravados de verdade (banco MuseScore General, licença MIT) pela libfluidsynth.

    apt install fluidsynth musescore-general-soundfont-lossless ; pip install numpy scipy
"""
import ctypes as C, ctypes.util, os
import numpy as np

SR = 44100
BANCOS = {"ms": "/usr/share/sounds/sf2/MuseScore_General_Full.sf2", "fl": "/usr/share/sounds/sf2/FluidR3_GM.sf2"}
_fs = _syn = None
_sf = {}


def _abrir():
    global _fs, _syn
    if _syn: return
    nome = ctypes.util.find_library("fluidsynth")
    if not nome: raise SystemExit("Falta a libfluidsynth: apt install fluidsynth musescore-general-soundfont-lossless")
    f = C.CDLL(nome); p, i, d, s = C.c_void_p, C.c_int, C.c_double, C.c_char_p
    for fn, r, a in (("new_fluid_settings", p, []), ("fluid_settings_setnum", i, [p, s, d]), ("fluid_settings_setint", i, [p, s, i]), ("new_fluid_synth", p, [p]),
                     ("fluid_synth_sfload", i, [p, s, i]), ("fluid_synth_program_select", i, [p, i, i, i, i]), ("fluid_synth_noteon", i, [p, i, i, i]), ("fluid_synth_noteoff", i, [p, i, i]),
                     ("fluid_synth_cc", i, [p, i, i, i]), ("fluid_synth_pitch_bend", i, [p, i, i]), ("fluid_synth_pitch_wheel_sens", i, [p, i, i]), ("fluid_synth_system_reset", i, [p]),
                     ("fluid_synth_write_float", i, [p, i, p, i, i, p, i, i]), ("fluid_set_log_function", p, [i, p, p]), ("fluid_synth_all_sounds_off", i, [p, i])):
        q = getattr(f, fn); q.restype = r; q.argtypes = a
    for n in range(1, 5): f.fluid_set_log_function(n, None, None)
    st = f.new_fluid_settings()
    f.fluid_settings_setnum(st, b"synth.sample-rate", float(SR)); f.fluid_settings_setnum(st, b"synth.gain", 0.5); f.fluid_settings_setint(st, b"synth.polyphony", 400)
    f.fluid_settings_setint(st, b"synth.reverb.active", 0); f.fluid_settings_setint(st, b"synth.chorus.active", 0); f.fluid_settings_setint(st, b"synth.dynamic-sample-loading", 1)
    _fs, _syn = f, f.new_fluid_synth(st)


def _banco(nome):
    if nome not in _sf:
        if not os.path.exists(BANCOS[nome]): raise SystemExit(f"Falta {BANCOS[nome]}")
        _sf[nome] = _fs.fluid_synth_sfload(_syn, BANCOS[nome].encode(), 0)
    return _sf[nome]


def tocar(banco, bank, prog, eventos, n):
    """eventos: (amostra, tipo, a, b), tipo em "on" (altura, força), "off" (altura, _), "cc" (número, valor), "bend" (0..16383, _). Devolve (n, 2)."""
    _abrir(); sf = _banco(banco); f = _fs; canal = 9 if bank == 128 else 0
    f.fluid_synth_system_reset(_syn); f.fluid_synth_program_select(_syn, canal, sf, bank, prog); f.fluid_synth_pitch_wheel_sens(_syn, canal, 2)
    out = np.zeros((n, 2), np.float32); pos = 0
    def anda(ate):
        nonlocal pos
        k = min(ate, n) - pos
        if k > 0: e = out[pos:].ctypes.data; f.fluid_synth_write_float(_syn, k, e, 0, 2, e, 1, 2); pos += k
    ordem = {"cc": 0, "bend": 1, "off": 2, "on": 3}
    for t, tipo, a, b in sorted(eventos, key=lambda e: (e[0], ordem[e[1]])):
        anda(int(t))
        if tipo == "on": f.fluid_synth_noteon(_syn, canal, int(a), int(np.clip(b, 1, 127)))
        elif tipo == "off": f.fluid_synth_noteoff(_syn, canal, int(a))
        elif tipo == "cc": f.fluid_synth_cc(_syn, canal, int(a), int(np.clip(b, 0, 127)))
        else: f.fluid_synth_pitch_bend(_syn, canal, int(a))
    anda(n); f.fluid_synth_all_sounds_off(_syn, -1); return out
