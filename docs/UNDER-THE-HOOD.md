# Under the hood

| | |
|---|---|
| Bytes explained | 16,384, 100% |
| Code | 11,161 bytes |
| Data | 5,223 bytes |
| Instructions | 5,338 |
| Commented | 2,138, 40.1% |
| Routines and labels | 852 |
| sha1 of the dump | `cb48969f27eaebf24c61f651399ec2433d85bcbc` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, 385 are written by hand, besides the names of the routines; the rest say which variable, which part of a sprite, which routine or which character is being looked at. The listing is in Spanish.

## More than four sprites on a line

An MSX only draws four sprites on the same line. Here the sprites form **a wheel**: each record points to the next. When the chip reports which one was left out, `que_sprite_primero` (0x8C1C) turns the wheel to start with that one in the next frame. So they flicker, but it isn't always the same one that vanishes.

## The player

![the player](imagenes/jugador.png)

*His eleven drawings. Those facing the other way are made on the fly by flipping them.*

He is three sprites fitted together, in two colours. Each pose is copied whole to video memory when needed.

## The floor is the screen

To know whether there is a floor, a pole, a cable or a piece, the game reads the character on the screen. It keeps no map, except the one for the snakes.

## Drawings without repeats

Of each character, **a run of equal lines is stored only once**, with a number saying where they are and how many. Sprites are stored in blocks of eight bytes, and empty ones take just one.

## What has been checked

- The screens, the full bonus and all the enemies, by playing with the keys in our emulator.
- The weapons, put in his hand by us.
- We haven't tried two players or a joystick.
- Not tested on a real MSX.
