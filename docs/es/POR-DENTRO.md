# Por dentro

| | |
|---|---|
| Bytes explicados | 16.384, el 100 % |
| Código | 11.161 bytes |
| Datos | 5.223 bytes |
| Instrucciones | 5.338 |
| Comentadas | 2.138, el 40,1 % |
| Rutinas y etiquetas | 852 |
| sha1 del volcado | `cb48969f27eaebf24c61f651399ec2433d85bcbc` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 385 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato del sprite, qué rutina o qué carácter se mira.

## Más de cuatro sprites en una línea

Un MSX solo pinta cuatro sprites en la misma línea. Aquí los sprites forman **una rueda**: cada ficha apunta a la siguiente. Cuando el chip avisa de cuál se ha quedado fuera, `que_sprite_primero` (0x8C1C) gira la rueda para empezar por ese en el siguiente cuadro. Así parpadean, pero no desaparece siempre el mismo.

## El jugador

![el jugador](../imagenes/jugador.png)

*Sus once dibujos. Los que miran al otro lado se sacan al vuelo, dándoles la vuelta.*

Son tres sprites encajados, de dos colores. Cada pose se copia entera a la memoria de vídeo cuando hace falta.

## El suelo es la pantalla

Para saber si hay suelo, un poste, un cable o una pieza, el juego lee el carácter que hay en la pantalla. No guarda ningún mapa, salvo el de las culebras.

## Dibujos sin repetir

De cada carácter solo se guarda **un trozo de líneas iguales una vez**, con un número que dice dónde están y cuántas son. Los sprites se guardan en trozos de ocho bytes, y los vacíos ocupan uno solo.

## Qué se ha comprobado

- Las pantallas, el premio entero y todos los enemigos, jugando con las teclas en nuestro emulador.
- Las armas, puestas por nosotros en la mano.
- No hemos jugado de dos en dos ni con joystick.
- No está probado en un MSX de verdad.
