# The screens

![the nine screens](imagenes/pantallas.png)

*The nine layouts. To get them we wrote the screen number in memory.*

There are **nine layouts, made from six halves**: three for the left and three for the right, in every combination. They repeat in order.

Screens go from 1 to 25, and each one says which enemies appear. After 25 it goes back to 4, and everyone moves faster.

Each half has seven places for pieces, and four are chosen by lot.

## How far our program got

It went **from screen 1 to 25** in a single game, with the keys and without touching memory: 175,750 points and six lives lost.

Before playing it works out the map: where you can go from each place. Then, before each step, it tries on a copy of the machine whether it survives two seconds that way. That is an advantage no player has.

## The demo

![the demo](imagenes/demostracion.gif)

*Touch nothing in the menu and it plays by itself. This is the cartridge's own doing.*

It has the keys written down, and how long each one lasts. It doesn't always pick up the same things, because the pieces change places and the keys don't.
