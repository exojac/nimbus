"""What the hero finds: moons, how each is hidden, gifts, benches, springs and talk."""
import math;
import from jacgame.game { Pad, Stage }
import from jacgame.level { Actor }

obj Lock {
    has moon: str,
        kind: str,
        id: str = "",
        blows: int = 0,
        left: float = 0.0,
        seconds: float = 0.0;
}

obj Finds {
    has at: dict[str, tuple[float, float, float]] = {},
        names: dict[str, str] = {},
        taken: set[str] = set(),
        locks: dict[str, Lock] = {},
        shut: set[str] = set(),
        pieces: dict[str, str] = {},
        springs: dict[str, float] = {},
        talk: str = "",
        held: str = "";
    def arrive(stage: Stage, actors: list[Actor], tale: Tale);
    def leave(ids: list[str]);
    def step(stage: Stage, hero: Hero, foes: Foes, tale: Tale, pad: Pad);
    def gather(stage: Stage, hero: Hero, tale: Tale);
    def take(stage: Stage, hero: Hero, tale: Tale, id: str);
    def unlock(stage: Stage, moon: str);
    def locked(stage: Stage, foes: Foes, tale: Tale);
    def benches(stage: Stage, hero: Hero, tale: Tale, pad: Pad);
    def struck(stage: Stage, blow: Blow) -> int;
    def wake(stage: Stage);
    def raise_up(stage: Stage, hero: Hero, tale: Tale);
}
