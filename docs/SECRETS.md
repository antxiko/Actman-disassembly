# Secrets

## ASCII is missing an R

![the title](imagenes/portada.png)

The first sign says **"ASCII COPORATION"**. That is how it is in the ROM, at 0xB363.

## Chance comes from the drawings

To choose which bits of the jigsaw you get, and which weapon appears in each cabinet, the game has no table of random numbers: it **reads the drawings of the characters** from a place that depends on the Z80's R register, and checks whether the bits are ones or zeros. The routine is `piezas_nuevas` (0x8A25).

## The wrong piece

If a screen gives you two identical pieces and you take the second, the game marks the first, because it searches by drawing and keeps the one it finds first. If you then lose a life, when the screen restarts the one you already had is back, and the other is missing.

## Code nobody calls

Three stray routines remain: a longer wait, one that hides sprites and one that writes two characters in a row.

## The makers of Candoo Ninja, Sasa and Telebunnie

A year earlier, Mass Tael Ltd also made [Candoo Ninja](https://antxiko.github.io/CandooNinja-disassembly/), [Sasa](https://antxiko.github.io/Sasa-disassembly/) and [Telebunnie](https://antxiko.github.io/Telebunnie-disassembly/) for ASCII.
