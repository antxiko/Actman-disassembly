# Actman - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Actman** (Mass Tael Ltd / ASCII, 1984) para MSX, un cartucho de 16 KB.

- **100 %** del binario explicado: 11.161 bytes de código y 5.223 de datos con nombre; ni un byte sin asignar.
- **40,1 %** de las instrucciones comentadas, 852 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Los nueve decorados, y hasta dónde llega nuestro programa: [LAS PANTALLAS](docs/es/LAS-PANTALLAS.md).
- Cuándo se puede dar a una rata: [LOS ENEMIGOS](docs/es/LOS-ENEMIGOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/Actman-disassembly/es/>
(en inglés: <https://antxiko.github.io/Actman-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `actman.rom` (sha1 `cb48969f...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
