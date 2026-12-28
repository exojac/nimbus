"""The Thunderhead: a crowned storm that slams, charges, throws and calls lightning."""
import math;
import random;
import from jacgame.game { Stage }
import from jacgame.poses { Gaze }
import from jacgame.level { Actor }
import from jacgame.objects { Coat }

obj Boss {
    has id: str = "",
        place: tuple[float, float, float] = (0.0, 0.0, 0.0),
        at: tuple[float, float, float] = (0.0, 0.0, 0.0),
        yaw: float = 180.0,
        full: int = 34,
        health: int = 34,
        arena: float = 23.0,
        mood: str = "asleep",
        left: float = 0.0,
        count: int = 0,
        aim: tuple[float, float] = (0.0, 1.0),
        start: tuple[float, float, float] = (0.0, 0.0, 0.0),
        goal: tuple[float, float, float] = (0.0, 0.0, 0.0),
        flash: float = 0.0,
        beaten: bool = False,
        last: str = "",
        keen: float = 0.0,
        dice: random.Random = random.Random(4);
    def arrive(stage: Stage, actors: list[Actor], beaten: bool);
    def leave(ids: list[str]);
    def awake -> bool;
    def phase -> int;
    def reset(stage: Stage);
    def step(stage: Stage, hero: Hero, orbs: Orbs);
    def watch(stage: Stage, hero: Hero);
    def choose(stage: Stage, hero: Hero);
    def enter(stage: Stage, mood: str, seconds: float);
    def act(stage: Stage, hero: Hero, orbs: Orbs);
    def struck(stage: Stage, blow: Blow) -> int;
}
