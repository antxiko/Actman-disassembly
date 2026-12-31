#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Los dibujos salen de la ROM; lo demas, del cartucho en marcha y jugado solo con el
teclado. Forzado, y dicho en la web: las pantallas de la 6 en adelante (el numero de pantalla escrito en la memoria), las armas en la mano
y los sonidos sueltos (se llama a su rutina).   Uso: escenas.py <carpeta de imagenes> <carpeta de sonidos> [cuales]"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import ctypes as ct  # noqa: E402
import numpy as np  # noqa: E402
import partida as J  # noqa: E402
import psg_sintesis as ps  # noqa: E402
import vdp  # noqa: E402
from maquina import ROM, Maquina, imagen  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402

CAR = sys.argv[1] if len(sys.argv) > 1 else "work/web/img"
SON = sys.argv[2] if len(sys.argv) > 2 else "work/web/audio"
MED = {}
CPU = 3579545.0


def gif(t, nombre, corte=None, escala=1, pausa=0):
    ims, cu = [], []
    for c, ix in t:
        im = imagen(ix)
        im = im.crop(corte) if corte else im
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        ims.append(im)
        cu.append(c)
    cu.append(t[-1][0] + 2)
    ms = [10 * max(2, round(b * 100 / 60) - round(a * 100 / 60)) for a, b in zip(cu, cu[1:])]
    ms[-1] += pausa
    p = os.path.join(CAR, nombre + ".gif")
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False, disposal=1)
    print("%-16s %4d imagenes %5.1f s %5d KB" % (nombre, len(ims), sum(ms) / 1000, os.path.getsize(p) // 1024), flush=True)


def png(m, nombre, corte=None, escala=2):
    im = imagen(m.indices())
    im = im.crop(corte) if corte else im
    im.convert("RGB").resize((im.width * escala, im.height * escala), Image.NEAREST).save(os.path.join(CAR, nombre + ".png"))


def onda(ev, ini, fin):
    """Los registros del PSG, escritos cada uno en su momento, a sonido."""
    reg, cuadros, k = [0] * 16, [], 0
    reg[7] = 0xBF
    paso = CPU / 240
    for q in range(int((fin - ini) / paso) + 1):
        c = {}
        while k < len(ev) and ev[k][0] < ini + (q + 1) * paso:
            if ev[k][1] < 16:
                c[ev[k][1]] = ev[k][2]
            k += 1
        cuadros.append(sorted(c.items()))
    return ps.sintetiza(cuadros, 240, {7: 0xB8})


def graba(m, nombre, corre):
    m.sonidos()
    a, antes = m.reloj, [(m.reloj, r, m.psg[r]) for r in range(14) if r != 13]      # como estaban los registros
    corre()
    o = onda(antes + m.sonidos(), a, m.reloj)
    ps.a_mp3(o, os.path.join(SON, nombre + ".mp3"))
    print("%-16s %5.1f s  maximo %.2f" % (nombre, len(o) / ps.MUESTREO, float(np.abs(o).max())), flush=True)


class Cinta:
    """Lo que se va viendo, de dos en dos cuadros, para un GIF."""
    def __init__(self, m=None, cada=3):
        self.m, self.t, self.cada = m, [], cada

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= self.cada):
            self.t.append((self.m.cuadro, self.m.indices()))


class Z(ct.Structure):
    _fields_ = [(k, ct.c_uint16) for k in ("pc", "sp", "ix", "iy")] + [(k, ct.c_uint8) for k in "afbcdehl"]




def sprites():
    """Los treinta y tres dibujos sueltos de la ROM, mas las once poses del jugador."""
    w = Image.new("RGB", (12 * 40 + 4, 4 * 40 + 4), (0, 0, 0))

    def trozos(a):
        n, a, o = ROM[a - 0x8000], a - 0x7FFF, []
        for _ in range(n):
            o += [0] * 8 if ROM[a] == 0xAA else ROM[a:a + 8]
            a += 1 if ROM[a] == 0xAA else 8
        return o

    def pon(d, x0, y0, col):
        for y in range(16):
            for x in range(16):
                if d[y + 16 * (x // 8)] >> (7 - x % 8) & 1:
                    w.paste(tuple(vdp.PALETA[col]), (x0 + 2 * x, y0 + 2 * y, x0 + 2 * x + 2, y0 + 2 * y + 2))
    d = trozos(0xAD9D)
    col = [11] * 3 + [15] * 3 + [7] * 6 + [15] * 3 + [9] * 4 + [7] * 6 + [9] * 3 + [15] * 5
    for k in range(len(d) // 32):
        pon(d[32 * k:32 * k + 32], 4 + k % 12 * 40, 4 + k // 12 * 40, col[k])
    w.save(os.path.join(CAR, "sprites.png"))
    w = Image.new("RGB", (11 * 48 + 4, 72), (0, 0, 0))
    for i, a in enumerate((0xAA51, 0xAAA4, 0xAAF7, 0xAB4A, 0xAB96, 0xABE2, 0xAC2E, 0xAC7A, 0xACC3, 0xAD1A, 0xAD58)):
        d = trozos(a)
        dx = 8 if i in (5, 9, 10) else 0
        for k, (x, y, c) in enumerate(((0, 8, 9), (0, 0, 12), (0, 16, 12), (16, 8, 7))):
            if 32 * k < len(d):
                if i == 5 and k == 2:
                    x = 8
                pon(d[32 * k:32 * k + 32], 4 + 48 * i + (x + (dx if k == 1 else 0)) * (2 if k < 3 else 1), 4 + 2 * y, c)
    w.save(os.path.join(CAR, "jugador.png"))


def portada():
    m = Maquina()
    m.hasta(0x8C58, tope=4000)
    m.cuadros(30)
    png(m, "portada")
    m.hasta(0x808E, tope=4000)
    m.cuadros(20)
    png(m, "menu")
    m.hasta(0x80B7, tope=6000)                                             # nadie toca nada: sale la demostracion
    m.hasta(0x8188, tope=3000)
    c = Cinta(m, 3)
    for _ in range(860):
        m.cuadros(1)
        c()
    gif(c.t, "demostracion")


def juega():
    """Las cinco primeras pantallas y el premio, seguidas."""
    p = J.Partida()
    m = p.m
    for n in range(6):
        c = Cinta(m, 4)
        p.mira = lambda: c() if len(c.t) < 1000 else None
        r = p.juega()
        print(n + 1, r, p.puntos(), p.b(0xE1D9), flush=True)
        MED["pantalla_%d" % (n + 1)] = [r, p.puntos()]
        for _ in range(150):
            m.pulsa()
            m.cuadros(1)
            p.mira()
        if n in (0, 5):
            gif(c.t, ("pantalla_1", 0, 0, 0, 0, "premio")[n])
        if not m.hasta(0x80D1, tope=3000):
            break
        p.lista()


def enemigos():
    """Un rato de las pantallas en que ya esta cada enemigo."""
    for n, pan, ini, dur in (("pajaros", 2, 200, 800), ("bolas", 9, 200, 800), ("culebras", 13, 200, 800), ("trampas", 17, 200, 800)):
        p = J.Partida(pan)
        m = p.m
        a, c = m.cuadro, Cinta(m, 3)
        p.mira = lambda: c() if ini <= m.cuadro - a < ini + dur else None
        print(n, p.juega(ini + dur), p.b(0xE297), flush=True)
        gif(c.t, n)


def pantallas():
    w = Image.new("RGB", (3 * 260 - 4, 3 * 196 - 4), (60, 60, 60))
    for n in range(9):
        p = J.Partida(n + 1)
        w.paste(imagen(p.m.indices()).convert("RGB"), (n % 3 * 260, n // 3 * 196))
    w.save(os.path.join(CAR, "pantallas.png"))


def armas():
    """La espada y el hacha, puestas en la mano: con la primera juega el piloto; el hacha se lanza desde lejos."""
    p = J.Partida(3)
    m, c = p.m, Cinta(p.m, 3)

    def llena(a):
        m.mem[0xE1B4], m.mem[0xE26C], m.mem[0xE26D] = a, 0x40, 4
    llena(1)
    usos = []
    p.mira = lambda: (llena(1), c(), usos.append(m.cuadro) if p.b(0xE293) else None)
    print("espada", p.juega(1500), p.puntos(), usos[:1], usos[-1:])
    gif([x for x in c.t if usos[0] - 120 <= x[0] <= usos[0] + 420], "espada")
    p = J.Partida(17)
    m, c = p.m, Cinta(p.m, 3)
    p.mira = c
    for k in range(560):
        llena(2)
        p.cuadro(*(["espacio"] if k % 30 in range(4, 10) else []))
        if p.muerto():
            break
    print("hacha", p.muerto(), p.puntos(), m.cuadro)
    gif(c.t, "hacha")


RUIDOS = {"patada": (0xBD6F, 0, 40), "espada": (0xBD84, 0, 40), "hacha": (0xBD8E, 0, 60), "trepar": (0xBDA5, 0, 40), "cable": (0xBDB2, 0, 60), "muerte": (0xBDC7, 0, 200), "pieza": (0xBDF3, 2, 60), "arma": (0xBE06, 0, 60),
          "bote": (0xBE10, 2, 40), "chispas": (0xBE1A, 2, 80), "delfin": (0xBE24, 1, 60), "jaula": (0xBE2E, 2, 80), "pajaro": (0xBE38, 1, 80), "culebras": (0xBE42, 2, 100), "menu": ((0xBE96, 0xBEA0), 0, 420),
          "hecha": ((0xBEAA, 0xBEB4), 0, 260), "premio": ((0xBEBE, 0xBEC8), 0, 420), "fondo": (0xBED2, 1, 300)}


def sonidos():
    """Cada sonido, puesto en su voz como lo pone el juego, y tocado con su rutina en cada interrupcion."""
    m = Maquina()
    m.hasta(0x808E, tope=4000)
    m.cuadros(5)
    for k, x in enumerate((0xCD, 0x55, 0xBC, 0x76, 0x18, 0xFA)):           # CALL BC55, HALT y vuelta
        m.mem[0xE210 + k] = x
    e = m.guarda()
    for n, (a, v, t) in RUIDOS.items():
        m.recupera(e)
        for q in (0xE39E, 0xE3A8, 0xE3B2):
            m.mem[q] = 0
        for r in (8, 9, 10):
            m.psg[r] = 0
        for i, q in enumerate(a if isinstance(a, tuple) else (a,)):
            for k in range(10):
                m.mem[(0xE39E, 0xE3A8, 0xE3B2)[v + i] + k] = ROM[q - 0x8000 + k]
        Z.in_dll(m.d, "z").pc = 0xE210
        graba(m, n, lambda: m.cuadros(t))


if __name__ == "__main__":
    for d in (CAR, SON):
        os.makedirs(d, exist_ok=True)
    que = sys.argv[3:] or ["sprites", "portada", "pantallas", "juega", "enemigos", "armas", "sonidos"]
    if os.path.exists("work/medidas.json"):
        MED.update(json.load(open("work/medidas.json", encoding="utf-8")))
    for q in que:
        globals()[q]()
    json.dump(MED, open("work/medidas.json", "w", encoding="utf-8"), indent=1)
