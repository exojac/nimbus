"""Play the kingdoms in a test, by the game's own rules."""
import math;
import random;
import from jacgame.trial { Trial }

def played -> tuple[Nimbus, Hero, Trial];
def stand(game: Nimbus, trial: Trial, at: tuple[float, float, float], yaw: float);
def crossed(skills: set[str], west: bool) -> bool;
def gathered(land: str, at: tuple[float, float, float]) -> list[str];
def wandered(at: tuple[float, float, float], seed: int);
