#!/usr/bin/env python3
"""Jugar, solo con las teclas.

    p = Partida()          empieza en NORMAL; Partida(pantalla=n) empieza en la n, escribiendo su numero
    p.juega()              juega la pantalla; devuelve "hecha" o "muere"

El piloto saca primero el mapa: con los enemigos quietos, por donde se puede ir desde cada sitio andando, trepando y soltandose por los
cables. Despues va a por la pieza mas cercana. Antes de cada paso prueba en una copia de la maquina que pasa si sigue, si espera, si da
una patada o si retrocede, y hace lo primero que no lo mate.
"""
import heapq
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import Maquina  # noqa: E402

DIRS = ("izquierda", "derecha", "arriba", "abajo")
ATRAS = {"izquierda": "derecha", "derecha": "izquierda", "arriba": "abajo", "abajo": "arriba"}


class Partida:
    def __init__(self, pantalla=None, m=None, antes=0):
        m = self.m = m or Maquina()
        self.mira = lambda: None
        self.pasos = 0
        if not m.hasta(0x808E, tope=4000):
            raise AssertionError("no sale el menu")
        m.cuadros(5 + antes)
        m.pulsa("espacio")
        if not m.hasta(0x83A5, tope=300):
            raise AssertionError("no empieza")
        m.pulsa()
        if pantalla:
            m.mem[0xE29E] = pantalla - 1
        self.lista()

    def b(self, a, n=1):
        return self.m.mem[a] if n == 1 else [self.m.mem[a + i] for i in range(n)]

    def lista(self):
        """Hasta que se puede jugar, y el mapa de esta pantalla."""
        if not self.m.hasta(0x8188, tope=3000):
            raise AssertionError("no se juega")
        self.m.cuadros(2)
        self.mapa()

    def sitio(self):
        return tuple(self.b(a) for a in (0xE1EF, 0xE1F0, 0xE19C)) + (self.b(0xE0AE) & 0x80,)

    def mapa(self):
        """Por donde se puede ir: de cada sitio, con cada direccion, adonde se llega y en cuantos cuadros."""
        m = self.m
        e0 = m.guarda()
        m.mem[0xE19A] = 0
        for k in range(28):                                               # nadie mas en pantalla
            m.mem[0xE0C6 + 7 * k] = 1
        for k in range(6):                                                # ni trampas donde pisar
            m.mem[0xE24D + 3 * k] = 1
        m.pulsa()
        m.cuadros(12)
        self.grafo = {}
        cola = [(self.sitio(), m.guarda())]
        visto = {cola[0][0]}
        while cola:
            s, e = cola.pop()
            self.grafo[s] = {}
            for d in DIRS:
                m.recupera(e)
                m.pulsa(d)
                for n in range(1, 260):
                    m.cuadros(1)
                    if self.b(0xE297) & 1:
                        break
                    if self.b(0xE1F1) or self.sitio() == s:
                        if n > 14 and not self.b(0xE1F1):
                            break
                        continue
                    q = self.sitio()
                    self.grafo[s][d] = (q, n)
                    if q not in visto:
                        visto.add(q)
                        m.pulsa()
                        cola.append((q, m.guarda()))
                    break
        m.recupera(e0)
        self.vuelta, self.campos = {}, {}
        for s, v in self.grafo.items():
            for q, n in v.values():
                self.vuelta.setdefault(q, []).append((s, n))

    def piezas(self):
        """Donde hay piezas, en casillas: lo que se ve en la pantalla, que es lo que mira el juego."""
        v = self.m.vram[0x1860:0x1AE0]
        return [96 + i for i, c in enumerate(v) if 0x1C <= c < 0x30]

    def coge(self, s, piezas):
        x, y, modo, _ = s
        if modo > 2 or modo == 1 and x & 4:
            return None
        c = (y + 0x10 >> 3) * 32 + (x >> 3) + (modo == 2)
        return c if c in piezas else None

    def ratas(self):
        """Las que andan sueltas, y su sitio."""
        r = []
        for k in range(6):
            o, y, x, _, _, _, e = self.b(0xE0C6 + 7 * k, 7)
            if not o and e < 0x10:
                r.append((y - 8, x))
        return r

    def jaulas(self):
        """Las que tienen la rata dentro: (linea del piso, columna)."""
        r = []
        for k in range(0 if self.b(0xE1BA) & 0x80 else self.b(0xE247) & 15):                               # hay jaulas de sobra: solo cuentan las primeras
            o, _, _, _, y, x = self.b(0xE1FD + 6 * k, 6)
            if not o:
                r.append((y - 8, x))
        return r

    def campo(self):
        """Lo que cuesta llegar desde cada sitio a la pieza mas cercana, lejos de las ratas. Se guarda mientras nada cambie."""
        pz, rt, ja = tuple(self.piezas()), tuple(self.ratas()), tuple(self.jaulas())
        if (pz, rt, ja) in self.campos:
            return self.campos[pz, rt, ja]
        cola = [(0, k, s) for k, s in enumerate(self.grafo) if self.coge(s, pz)]
        for y, x in ja:                                                    # a la rata se la llama desde lejos, para verla venir
            if any(abs((p // 32) * 8 - 16 - y) < 4 and abs(p % 32 * 8 - x) < 56 for p in pz):
                cola += [(120, 1000 + k, s) for k, s in enumerate(self.grafo) if s[1] == y and s[2] < 3 and not s[3] and 28 <= abs(s[0] - x) <= 44 and self.mismo_piso(y, s[0], x)]
        d, k = {}, 5000
        for c, _, s in cola:
            d[s] = min(c, d.get(s, 9999))
        heapq.heapify(cola)
        while cola:
            c, _, q = heapq.heappop(cola)
            if c > d[q]:
                continue
            x = (q[0] - 32) & 255 if q[3] else q[0]
            mas = sum(40 for ry, rx in rt if abs(ry - q[1]) < 18 and abs(rx - x) < 30) + sum(300 for jy, jx in ja if q[2] < 3 and jy == q[1] and abs(jx - x) < 22)
            for a, n in self.vuelta.get(q, ()):
                if c + n + mas < d.get(a, 99999):
                    d[a] = c + n + mas
                    k += 1
                    heapq.heappush(cola, (d[a], k, a))
        if len(self.campos) > 60:
            self.campos.clear()
        self.campos[pz, rt, ja] = d
        return d

    def muerto(self):
        return bool(self.b(0xE297) & 1)

    def falta(self):
        return self.campo().get(self.sitio(), 3000) + 400 * len(self.piezas())

    def norma(self):
        """Lo que toca ahora segun las reglas: (teclas, cuadros)."""
        if self.b(0xE1F1) or self.b(0xE1F3):
            return (), 1
        s = self.sitio()
        if s[2] < 3:
            c = self.caza(s)
            if c:
                return c
            for y, x in self.jaulas():
                if y == s[1] and 26 <= abs(x - s[0]) <= 46 and self.campo().get(s, 0) == 120 and self.mismo_piso(y, s[0], x):
                    return (), 6
        d = self.campo()
        g = [(d.get(q, 9999) + n, k) for k, (q, n) in self.grafo.get(s, {}).items()]
        return ((min(g)[1],), 4) if g and min(g)[0] < 9999 else ((), 4)

    def mismo_piso(self, y, a, b):
        """Hay suelo de una columna a la otra, sin hueco."""
        f = 0x1800 + (y + 0x18 >> 3) * 32
        return all(7 <= self.m.vram[f + c] <= 9 for c in range(min(a, b) + 8 >> 3, (max(a, b) + 8 >> 3) + 1))

    def caza(self, s):
        """Con una rata suelta en el mismo piso: a un paso de ella, mirandola, y la patada cuando se pone de pie."""
        x = (s[0] - 32) & 255 if s[3] else s[0]
        for k in range(6):
            o, ry, rx, dib, _, _, e = self.b(0xE0C6 + 7 * k, 7)
            dx = rx - x
            if o or e > 15 or abs(ry - 8 - s[1]) > 4 or abs(dx) > 40:
                continue
            if not self.mismo_piso(s[1], x, rx):
                continue
            ve, huye = ("derecha", "izquierda") if dx > 0 else ("izquierda", "derecha")
            mira = s[2] == (2 if dx > 0 else 1)
            if dib in (0x18, 0xA8) and mira and 8 <= abs(dx) <= 20:
                return ("espacio",), 3
            van = self.grafo.get(s, {})                                    # nunca hacia un borde
            if abs(dx) < 12 and huye in van:
                return (huye,), 5
            if ve in van and (abs(dx) > 20 or not mira):
                return (ve,), 2
            return (), 3
        return None

    def ensaya(self, plan, luego):
        """En una copia: el plan y despues la norma. (vive, lo que ha avanzado)."""
        m = self.m
        e, antes = m.guarda(), self.puntos()
        fin = m.cuadro + sum(n for _, n in plan) + luego
        while m.cuadro < fin and not self.muerto():
            teclas, n = plan.pop(0) if plan else self.norma()
            m.pulsa(*teclas)
            for _ in range(n):
                m.cuadros(1)
                if self.muerto():
                    break
        vale = (0, m.cuadro) if self.muerto() else (1, (self.puntos() - antes) // 3 - self.falta())
        m.recupera(e)
        return vale

    def paso(self):
        """La norma, si con ella vive dos segundos; si no, el plan que mejor acabe."""
        if self.ensaya([], 130)[0]:
            return None
        s, patada = self.sitio(), (("espacio",), 12)
        planes = [[((), k)] for k in (10, 30, 60, 100)] + [[((), k), patada] for k in (0, 8, 16, 30, 45, 60)]
        planes += [[((d,), k)] for d in self.grafo.get(s, {}) for k in (6, 16, 36, 70)]
        planes += [[((d,), 6), patada] for d in self.grafo.get(s, {}) if d in ("izquierda", "derecha")]
        return max(planes, key=lambda q: self.ensaya(list(q), 90))

    def cuadro(self, *teclas):
        self.m.pulsa(*teclas)
        self.m.cuadros(1)
        self.mira()

    def juega(self, tope=14000):
        a, vio = self.m.cuadro, self.mira
        while self.m.cuadro - a < tope:
            if self.muerto():
                return "muere"
            if self.b(0xE297) & 0x60:
                return "hecha"
            self.mira = lambda: None
            plan = self.paso()
            self.mira = vio
            fin = self.m.cuadro + 50
            while (plan or plan is None and self.m.cuadro < fin) and not self.muerto() and not self.b(0xE297) & 0x60:
                q, n = plan.pop(0) if plan else self.norma()
                for _ in range(n):
                    self.cuadro(*q)
                    if self.muerto():
                        break
            self.pasos += 1
        return "tope"

    def puntos(self):
        return int("".join(chr(self.m.vram[0x1801 + i]) for i in range(7)))


if __name__ == "__main__":
    import time
    t = time.time()
    p = Partida(int(sys.argv[1]) if len(sys.argv) > 1 and sys.argv[1] != "0" else None)
    print("mapa", len(p.grafo), "%.1f s" % (time.time() - t), "piezas", [divmod(x, 32) for x in p.piezas()], flush=True)
    for _ in range(int(sys.argv[2]) if len(sys.argv) > 2 else 12):
        a = p.m.cuadro
        r = p.juega()
        print("premio" if p.b(0xE1BA) & 0x80 else "pantalla", p.b(0xE29E) & 31, r, "%.0f s" % ((p.m.cuadro - a) / 60), p.puntos(), "piezas", p.b(0xE2A9), "vidas", p.b(0xE2A7), "%.0f s de reloj" % (time.time() - t), flush=True)
        p.m.pulsa()
        if r == "tope" or not p.m.hasta(0x80D1, 0x805E, tope=3000) or p.b(0xE2A7) < 1:
            break
        p.lista()
