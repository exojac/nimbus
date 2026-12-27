"""Things that fly and hurt: thrown orbs, spreading rings and bolts from the sky."""
import math;
import from jacgame.game { Stage }
import from jacgame.objects { Lamp }

obj Orb {
    has id: str,
        at: tuple[float, float, float],
        speed: tuple[float, float, float],
        left: float = 4.0;
}

obj Wave {
    has id: str,
        at: tuple[float, float, float],
        most: float,
        size: float = 1.0;
}

obj Bolt {
    has id: str,
        at: tuple[float, float, float],
        left: float,
        fallen: bool = False;
}

obj Orbs {
    has flying: list[Orb] = [],
        waves: list[Wave] = [],
        bolts: list[Bolt] = [],
        made: int = 0;
    def throw(
        stage: Stage,
        at: tuple[float, float, float],
        goal: tuple[float, float, float],
        speed: float,
        turn: float = 0.0,
    );
    def spread(stage: Stage, at: tuple[float, float, float], most: float);
    def call_down(stage: Stage, at: tuple[float, float, float], after: float);
    def step(stage: Stage, hero: Hero);
    def struck(stage: Stage, blow: Blow) -> int;
    def clear(stage: Stage);
}
