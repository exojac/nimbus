"""Nimbus: a cloud-haired hero gathers the moons a storm scattered over four kingdoms.

`world.scene` places the kingdoms of `assets/areas`, `assets` holds what they look like,
`parts` what an entity can be, and `rules` is the game.
"""
import from jacgame.game { Game }
import from jacgame.level { Level }
import from jacgame.scene { schema }

glob world: Level = Level(
    "world.scene",
    kinds=[
        schema[Moon](),
        schema[Glim](),
        schema[Heart](),
        schema[Gift](),
        schema[Bench](),
        schema[Foe](),
        schema[Crystal](),
        schema[Bell](),
        schema[Piece](),
        schema[Spring](),
        schema[Talk](),
        schema[Gate](),
        schema[Tyrant](),
    ],
);

with entry:__main__ {
    Game(
        Nimbus(world),
        world,
        KEYS,
        "Nimbus",
        grab=True,
        font="fonts/LilitaOne",
        buttons=BUTTONS,
    ).run();
}
