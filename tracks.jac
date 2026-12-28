"""Footprints: what the hero leaves in sand and snow, until later steps replace them."""
import math;
import from jacgame.game { Stage }
import from jacgame.image { Image }
import from jacgame.mesh { Surface }
import from jacgame.objects { Stamp }

glob KEPT: int = 56;

obj Tracks {
    has snow: Surface | None = None,
        sand: Surface | None = None,
        count: int = 0,
        far: float = 0.0,
        was: tuple[float, float, float] = (0.0, 0.0, 0.0);
    def begin(stage: Stage);
    def step(stage: Stage, hero: Hero, land: str);
    def print(stage: Stage, hero: Hero, worn: Surface);
}

def pressed(color: tuple[float, float, float]) -> Surface;
