"""What the player has earned, what is kept of it, and what the game says about it."""
import from jacgame.game { Stage }

glob STEP: float = 1.0 / 60.0,
     HEARTS: int = 5,
     LIGHT: int = 9,
     PICTURES: list[str] = ["auto", "low", "medium", "high", "ultra"];

obj Tale {
    has found: set[str] = set(),
        skills: set[str] = set(),
        benches: dict[str, list[float]] = {},
        lands: set[str] = set(),
        home: str = "",
        opened: bool = False,
        won: bool = False,
        picture: str = "auto",
        title: str = "",
        under: str = "",
        shown: float = 0.0,
        low: bool = False,
        speech: str = "",
        clock: float = 0.0;
    def load(stage: Stage);
    def keep(stage: Stage);
    def tell(title: str, under: str, seconds: float = 3.5, low: bool = False);
    def pass_time;
    def moons -> int;
    def most -> int;
}
