# Secretos

## A ASCII le falta una R

![la portada](../imagenes/portada.png)

El primer letrero dice **«ASCII COPORATION»**. Está así en la ROM, en 0xB363.

## Las suertes salen de los dibujos

Para elegir qué trozos del rompecabezas te tocan, y qué arma sale en cada armario, el juego no tiene una tabla de números al azar: **lee los dibujos de los caracteres** desde un sitio que depende del registro R del Z80, y mira si los bits son unos o ceros. Es la rutina `piezas_nuevas` (0x8A25).

## La pieza equivocada

Si en una pantalla te tocan dos piezas iguales y coges la segunda, el juego apunta la primera, porque busca por el dibujo y se queda con la que encuentra antes. Si después pierdes una vida, al repetir la pantalla vuelve la que ya tenías, y falta la otra.

## Código que no llama nadie

Quedan tres rutinas sueltas: una espera más larga, otra que esconde sprites y otra que escribe dos caracteres seguidos.

## Los mismos de Candoo Ninja, Sasa y Telebunnie

Mass Tael Ltd hizo también, para ASCII y un año antes, [Candoo Ninja](https://antxiko.github.io/CandooNinja-disassembly/es/), [Sasa](https://antxiko.github.io/Sasa-disassembly/es/) y [Telebunnie](https://antxiko.github.io/Telebunnie-disassembly/es/).
