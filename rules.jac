"""The game: the hero, creatures, boss and kingdoms, moved on by a step at a time.

`begin` sets everything play changes, and `tick` moves it on by a sixtieth of a second.
They read nothing but the stage and the pad, so Studio can pause, rewind and replay.
"""
import math;
import from jacgame.camera { Perspective, Sun }
import from jacgame.deferred { Air, Look }
import from jacgame.game { Pad, Rules, Stage }
import from jacgame.hud { Panel }
import from jacgame.level { Actor, Level }

glob KEYS: dict[str, str] = {
         "KeyW": "ahead",
         "ArrowUp": "ahead",
         "KeyS": "back",
         "ArrowDown": "back",
         "KeyA": "left",
         "ArrowLeft": "left",
         "KeyD": "right",
         "ArrowRight": "right",
         "Space": "jump",
         "ShiftLeft": "dash",
         "KeyK": "dash",
         "MouseLeft": "strike",
         "KeyJ": "strike",
         "KeyC": "slam",
         "MouseRight": "slam",
         "KeyQ": "heal",
         "KeyE": "use",
         "KeyT": "travel",
         "KeyV": "picture",
         "KeyP": "pause",
         "KeyF": "fullscreen",
     },
     BUTTONS: dict[int, str] = {
         0: "jump",
         1: "dash",
         2: "strike",
         3: "heal",
         4: "slam",
         5: "dash",
         6: "use",
         7: "travel",
         8: "picture",
         9: "pause",
     },
     MOONS: dict[str, int] = {
         "vale": 14,
         "dunes": 13,
         "frost": 13,
         "gloom": 13,
         "crown": 3,
     },
     DOOR: int = 20,
     FERRY: list[tuple[float, float, float]] = [
         (0.0, 11.75, -1.0),
         (120.0, 119.95, 31.8),
     ];

obj Nimbus(Rules) {
    has level: Level | None = None,
        hero: Hero | None = None,
        tale: Tale = Tale(),
        foes: Foes = Foes(),
        orbs: Orbs = Orbs(),
        boss: Boss = Boss(),
        finds: Finds = Finds(),
        screen: Screen = Screen(),
        glow: Glow = Glow(),
        tracks: Tracks = Tracks(),
        land: str = "vale",
        mood: Mood | None = None,
        calm: float = 0.0,
        still: float = 0.0,
        waiting: bool = True,
        waited: float = 0.0,
        fade: float = 1.0,
        sailed: float = 0.0,
        cloud: tuple[float, float, float] = FERRY[0],
        aboard: bool = False;
    override def begin(stage: Stage);
    override def tick(stage: Stage, pad: Pad);
    override def arrive(stage: Stage, actors: list[Actor]);
    override def leave(stage: Stage, ids: list[str]);
    override def eye -> Perspective;
    override def sun -> Sun;
    override def air(scene: Air) -> Air;
    override def look -> Look;
    override def treads -> list[tuple[float, float, float, float]];
    override def goal -> str;
    override def hud(panel: Panel);
    def spot(stage: Stage) -> tuple[float, float, float, float];
    def start_at(stage: Stage, hero: Hero);
    def strikes(stage: Stage, hero: Hero);
    def travel(stage: Stage, hero: Hero, pad: Pad);
    def picture(stage: Stage, pad: Pad);
    def region(stage: Stage, hero: Hero);
    def gates(stage: Stage, hero: Hero);
    def sail(stage: Stage);
    def carry(stage: Stage, hero: Hero, was: tuple[float, float, float]);
    def aim -> tuple[str, float, float];
}
