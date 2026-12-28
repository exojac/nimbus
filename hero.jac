"""The hero: running, jumps, abilities, swimming, striking, healing and being hurt."""
import math;
import from jacgame.camera { Perspective }
import from jacgame.game { Pad, Stage }
import from jacgame.poses { Gaze, Performer, lone }
import from jacgame.objects { Coat }
import from jacgame.runner { Follower, Runner }

glob JUMPS: list[float] = [2.7, 3.3, 4.7];

obj Blow {
    has at: tuple[float, float, float],
        reach: float,
        power: int = 1,
        down: bool = False;
}

obj Hero {
    has run: Runner,
        camera: Follower = Follower(away=6.4, rise=1.35),
        hearts: int = 5,
        light: int = 0,
        safe: float = 0.0,
        spare: bool = True,
        wing: bool = True,
        chain: int = 0,
        stood: float = 1.0,
        cooled: float = 0.0,
        dashed: float = 0.0,
        dashing: float = 0.0,
        slamming: float = 0.0,
        healing: float = 0.0,
        breath: float = 1.0,
        swimming: bool = False,
        resting: bool = False,
        cheer: float = 0.0,
        down: float = 0.0,
        side: bool = False,
        swung: float = 0.0,
        shake: float = 0.0,
        shaken: float = 0.0,
        spring: float = 0.0,
        springing: float = 0.0,
        tilt: float = 0.0,
        faced: float = 0.0,
        strode: float = 0.0,
        wide: float = 0.0,
        press: float = 0.0,
        bulk: tuple[float, float, float, float] = (0.0, 0.0, 0.0, 0.0),
        room: float = 1.0,
        hit: float = 0.0,
        hit_at: tuple[float, float, float] = (0.0, 0.0, 0.0),
        idled: float = 0.0,
        seen: tuple[float, float, float] = (0.0, 0.0, 0.0),
        curious: float = 0.0,
        faces: float = 0.0,
        fell: float = 0.0,
        blow: Blow | None = None,
        solid: list[tuple[float, float, float]] = [];
    def step(stage: Stage, pad: Pad, tale: Tale);
    def jumps(stage: Stage, pad: Pad, tale: Tale);
    def dash(stage: Stage, pad: Pad, tale: Tale);
    def slam(stage: Stage, pad: Pad);
    def swim(stage: Stage, pad: Pad);
    def strike(stage: Stage, pad: Pad);
    def heal(stage: Stage, pad: Pad, tale: Tale);
    def connect(stage: Stage, count: int);
    def bounce(stage: Stage, rise: float);
    def hurt(stage: Stage, source: tuple[float, float, float], power: int = 1);
    def slip(stage: Stage);
    def show(stage: Stage);
    def move_like_life(stage: Stage);
    def look_about(stage: Stage);
    def emote(stage: Stage);
    def settle(at: tuple[float, float, float], yaw: float);
    def follow(stage: Stage);
    def clearing -> float;
    def regard;
    def eye -> Perspective;
    def busy -> bool;
    def clings -> bool;
}
