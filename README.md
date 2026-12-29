# Nimbus

A cloud-haired hero gathers the moons a storm scattered over four kingdoms.

![The west arch of Clover Vale](media/clover-vale.jpg)

| | |
|---|---|
| ![The hero among the daisies](media/hero.jpg) | ![The meadow where the game begins](media/meadow.jpg) |
| ![The mesas of the Amber Dunes](media/amber-dunes.jpg) | ![The ice cave of Frostpeak](media/frostpeak.jpg) |
| ![Mushrooms light Gloomwood](media/gloomwood.jpg) | ![The Thunderhead in the Storm Crown](media/storm-crown.jpg) |

An open-world 3D platformer written in Jac on JacGame, the game engine that comes with [exojac](https://github.com/exojac/exojac). It runs in a browser with WebGPU, or as a program of its own.

- **Four kingdoms and a crown in the sky:** Clover Vale, the Amber Dunes, Frostpeak, Gloomwood and the Storm Crown, joined by bridges, with 56 moons to find.
- **Abilities that open the world:** a dash over the broken bridge, claws up the wall of ice, wings to the far west.
- **Benches to rest at,** light to gather and heal with, creatures to strike, and the Thunderhead at the end.
- **An air of its own in each kingdom:** clouds with volume that shade the ground, mist, stars and lightning, which turn into one another as you cross a bridge.
- **Lit by what is in it:** each moon, glim, crystal, mushroom, bench and spell gives light, and so does the bolt in the hero's hand.
- **Real grass, leaves and fur:** tens of thousands of clumps of grass, flowers, ferns and trees, every blade and leaf of them geometry. Grass parts for whoever walks through it.
- **Made as text:** models (`.clay`), movement (`.moves`), music (`.tune`) and effects (`.effect`) are files you can read and edit. There is not one image among them: rock, sand, bark and cloth come from the engine's own textures, which are text too.

## Play it

**You need an exojac newer than 0.8.6.** The game uses parts of the engine that no public release has yet. With one that has them:

```sh
exojac dev Nimbus             # in a browser, built again at each edit
exojac run Nimbus_desktop     # in a window of its own
exojac test                   # plays every kingdom, 32 tests
```

| | Keyboard and mouse | Gamepad |
|---|---|---|
| Run, look | WASD or the arrows, mouse | Sticks |
| Jump. The third in a row, each as you land, is the highest | Space | A |
| Dash | Left Shift or K | B or right shoulder |
| Strike | Click or J | X |
| Heal | Q | Y |
| Slam | Right click or C | Left shoulder |
| Use, rest | E | Left trigger |
| Travel to another bench, while resting | T | Right trigger |
| Picture: auto, low, medium, high or ultra. Auto starts at high and goes down if the graphics card cannot keep up | V | Back |
| Pause, full screen | P, F | Start |

## Where things are

| | |
|---|---|
| `world.scene`, `assets/areas` | The world and its kingdoms |
| `assets` | Models, movement, music and effects |
| `lands.jac` | The kingdoms, and the sun, the air and the look of each |
| `glow.jac` | What gives light, and the storm's lightning |
| `hero.jac`, `foes.jac`, `boss.jac`, `finds.jac` | The hero, the creatures, the Thunderhead, the moons |
| `rules.jac` | The game, a step at a time |
| `trial.test.jac` | Tests that play it |

## License

[MIT](LICENSE). The typeface Lilita One is under the SIL Open Font License, in [`assets/fonts/LilitaOne-OFL.txt`](assets/fonts/LilitaOne-OFL.txt).
