"""The kingdoms: where each is, its music, and its mood.

A mood is the sun, the air and how the camera takes the picture. The moods are mixed as
the hero crosses from one kingdom into another.
"""
import math;
import from jacgame.camera { Sun }
import from jacgame.deferred { Air, Look }

obj Mood {
    has sun: Sun,
        air: Air,
        look: Look,
        lamp: float = 0.0,
        storm: float = 0.0;
    def mixed(other: Mood, share: float) -> Mood;
}

obj Land {
    has key: str,
        name: str,
        under: str,
        at: tuple[float, float, float],
        music: str,
        mood: Mood;
}

def moods -> dict[str, Mood];
def nearest(at: tuple[float, float, float]) -> Land;
