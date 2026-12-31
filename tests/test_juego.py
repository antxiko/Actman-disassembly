"""El cartucho ejecutado. Hace falta la BIOS de un MSX1 japones (variable MSX_BIOS)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import partida as J  # noqa: E402


class Juego(unittest.TestCase):
    def test_la_primera_pantalla(self):
        p = J.Partida()
        self.assertEqual(p.juega(), "hecha")
        self.assertEqual((p.b(0xE2A9), p.b(0xE2A7)), (8, 6))
        self.assertGreaterEqual(p.puntos(), 8 * 250)

    def test_la_rata_solo_de_pie(self):
        """El mismo golpe, a la misma distancia: a cuatro patas no le hace nada, y de pie si."""
        r = {}
        for dib in (0xA0, 0xA8):
            p = J.Partida()
            m = p.m
            for a, v in ((0xE0C6, 0), (0xE0C7, 96), (0xE0C8, 36), (0xE0C9, dib), (0xE0CC, 1), (0xE1FD, 1), (0xE225, 30)):
                m.mem[a] = v
            m.pulsa("espacio")
            m.cuadros(8)
            r[dib] = m.mem[0xE0CC] >= 0x10
        self.assertEqual(r, {0xA0: False, 0xA8: True})


if __name__ == "__main__":
    unittest.main()
