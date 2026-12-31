"""Lo que el reensamblado no puede cazar. Sin numpy ni PIL ni BIOS: solo la ROM y el listado."""
import collections
import hashlib
import json
import os
import re
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


with open(os.path.join(RAIZ, "actman.rom"), "rb") as _f:
    ROM = _f.read()
ASM, NOTAS = lee("src", "actman.asm"), lee("src", "actman.notes")
INS = [(int(m.group(2), 16), ";" in m.group(3)) for m in re.finditer(r"^\t(?!def[bwms])([^;\n]+?)\s*;([0-9a-f]{4})(.*)$", ASM, re.M)]
DATOS = [(int(a, 16), int(b, 16)) for a, b in re.findall(r"^D 0x([0-9A-F]{4}) 0x([0-9A-F]{4})", NOTAS, re.M)]


class Listado(unittest.TestCase):
    def test_la_rom(self):
        self.assertEqual(hashlib.sha1(ROM).hexdigest(), "cb48969f27eaebf24c61f651399ec2433d85bcbc")

    def test_cuarenta_por_ciento_comentado(self):
        self.assertGreaterEqual(100 * sum(c for _, c in INS), 40 * len(INS))

    def test_las_llamadas_tienen_nombre(self):
        self.assertLessEqual(set(re.findall(r"call (?:n?[zc],|p[oe]?,|m,)?(L_[0-9A-F]{4})", ASM)), set())

    def test_notas_en_su_sitio(self):
        donde, hay = [int(x, 16) for x in re.findall(r"^C 0x([0-9A-F]{4})", NOTAS, re.M)], {a for a, _ in INS}
        self.assertEqual([hex(d) for d in donde if d not in hay], [])
        self.assertEqual([hex(d) for d, n in collections.Counter(donde).items() if n > 1], [])

    def test_ni_un_byte_sin_explicar(self):
        dueno = bytearray(0x4000)
        for k, a, b in json.loads(lee("work", "actman.trace.json"))["blocks"]:
            if k == "c":
                dueno[a - 0x8000:b - 0x8000] = b"\x01" * (b - a)
        for a, b in DATOS:
            self.assertFalse(any(dueno[a - 0x8000:b - 0x8000]), hex(a))
            dueno[a - 0x8000:b - 0x8000] = b"\x02" * (b - a)
        self.assertEqual(dueno.count(0), 0)

    def test_nueve_decorados_con_seis_mitades(self):
        p = [tuple(ROM[0x38AC + 4 * k + 2 * i] | ROM[0x38AD + 4 * k + 2 * i] << 8 for i in (0, 1)) for k in range(9)]
        self.assertEqual((len(set(p)), len({a for a, _ in p}), len({b for _, b in p})), (9, 3, 3))

    def test_la_errata(self):
        self.assertIn(b"ASCII]COPORATION", ROM[0x3363:0x339C])

    def test_las_72_notas_bajan(self):
        n = [ROM[0x3BC5 + 2 * k] | ROM[0x3BC6 + 2 * k] << 8 for k in range(72)]
        self.assertEqual(n, sorted(n, reverse=True))

    def test_cada_enemigo_desde_su_pantalla(self):
        f = [ROM[0x327A + 2 * n] for n in range(1, 26)]
        self.assertEqual([next(n for n, x in enumerate(f, 1) if x >> k & 1) for k in range(6)], [1, 2, 3, 7, 10, 14])


if __name__ == "__main__":
    unittest.main()
