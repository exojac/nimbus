"""The creatures: puffs chase, hoppers pounce, floaters throw and brutes charge."""
import math;
import from jacgame.game { Stage }
import from jacgame.level { Actor }
import from jacgame.objects { Coat }
import from jacgame.runner { Runner }

obj Beast {
    has id: str,
        kind: str,
        home: tuple[float, float, float],
        reach: float,
        speed: float,
        full: int,
        health: int,
        guards: str,
        run: Runner,
        mood: str = "rest",
        left: float = 1.0,
        flash: float = 0.0,
        aim: tuple[float, float] = (0.0, 1.0),
        gone: bool = False,
        coated: str = "";
}

obj Foes {
    has beasts: dict[str, Beast] = {},
        beaten: int = 0,
        clock: float = 0.0;
    def arrive(stage: Stage, actors: list[Actor]);
    def leave(ids: list[str]);
    def step(stage: Stage, hero: Hero, orbs: Orbs);
    def puff(beast: Beast, hero: Hero) -> tuple[float, float];
    def hopper(stage: Stage, beast: Beast, hero: Hero) -> tuple[float, float];
    def floater(
        stage: Stage, beast: Beast, hero: Hero, orbs: Orbs
    ) -> tuple[float, float];
    def brute(stage: Stage, beast: Beast, hero: Hero) -> tuple[float, float];
    def touch(stage: Stage, beast: Beast, hero: Hero);
    def struck(stage: Stage, blow: Blow, source: tuple[float, float, float]) -> int;
    def wound(
        stage: Stage, beast: Beast, power: int, source: tuple[float, float, float]
    );
    def paint(stage: Stage, beast: Beast);
    def guarded(moon: str) -> bool;
    def wake(stage: Stage);
}
