"""The light that things give off: moons, glims, crystals, benches, and the hero's
bolt."""
import math;
import from jacgame.game { Stage }
import from jacgame.level { Actor }
import from jacgame.objects { Lamp }

obj Shine {
    has color: tuple[float, float, float],
        reach: float,
        up: float = 0.5,
        side: float = 0.0,
        back: float = 0.0,
        shadow: bool = False;
    def lamp(
        at: tuple[float, float, float], yaw: float = 0.0, much: float = 1.0
    ) -> Lamp;
}

obj Glow {
    has flash: float = 0.0,
        next: float = 3.0,
        clock: float = 0.0,
        where: tuple[float, float] = (0.0, 0.0),
        roofed: bool = False,
        shelter: float = 0.0;
    def arrive(stage: Stage, actors: list[Actor]);
    def step(stage: Stage, hero: Hero, mood: Mood);
    def bolt(stage: Stage, hero: Hero, mood: Mood);
    def rim(stage: Stage, hero: Hero, mood: Mood);
    def storm(stage: Stage, hero: Hero, mood: Mood);
}
