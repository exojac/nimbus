"""What lies over the picture: hearts, light, moons, the way to go and the news."""
import math;
import from jacgame.hud { Panel }

obj Screen {
    has shade: float = 1.0,
        boss: float = 0.0,
        named: str = "",
        goal: str = "",
        talk: str = "",
        hint: str = "",
        bearing: float = 0.0,
        away: float = 0.0,
        here_moons: int = 0,
        all_moons: int = 0;
    def draw(panel: Panel, hero: Hero, tale: Tale);
    def meters(panel: Panel, hero: Hero, tale: Tale);
    def way(panel: Panel);
    def news(panel: Panel, tale: Tale);
    def moon(panel: Panel, x: float, y: float, size: float);
    def heart(panel: Panel, x: float, y: float, size: float, color: int);
}
