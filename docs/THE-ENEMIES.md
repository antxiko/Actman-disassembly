# The enemies

![the sprites](imagenes/sprites.png)

*All those in the ROM. Top, the rat, the dolphin and the snake on a cable; middle, the bird, the axe and the snake on a pole; bottom, the ball, the burst and the spark.*

| | From screen | How many at most |
|---|---|---|
| Rats | 1 | 6 |
| Birds | 2 | 4 |
| Dolphins | 3 | 3 |
| Balls | 7 | 2 |
| Snakes | 10 | 3 |
| Traps | 14 | 2 |

*In the GIFs on this page we wrote the screen number in memory, to start where each one already appears.*

## The rats

They stay in their cage until you step on their floor less than 48 dots away. Then they come out, and go for you if you are near.

**You can only hit them when they stand up**, one step in three, and if you are facing them. On all fours the kick does nothing. The exception is the sword pointing down, which always works.

Every screen has six cages, but the first ones only have four real rats: the other two never open.

## The birds and the dolphins

![birds](imagenes/pajaros.gif)

Birds cross the screen, work out the way and dive at you. Dolphins swim below and jump when you are above them, but **if you are in the upper part they don't try**.

## The balls

![balls](imagenes/bolas.gif)

They bounce on the floors. They come in from the side opposite yours.

## The snakes

![snakes](imagenes/culebras.gif)

They travel along poles and cables. Each layout stores **a map of corners** saying where you can go from each one; they choose the way that brings them closer to you.

## The traps

![traps](imagenes/trampas.gif)

They settle on a floor in the half of the screen where you are not. They fire a spark at you, in one of sixteen directions. They also kill if you step on them. Only the axe breaks them.
