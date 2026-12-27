"""What an entity of this game can be, beside the engine's own components.

Each is data that the scene files and Studio set. What it does is in the rules.
"""
import from jacgame.scene { Component }

node Moon(Component) {}

node Glim(Component) {}

node Heart(Component) {}

node Gift(Component) {
    has skill: str = "dash";
}

node Bench(Component) {}

node Foe(Component) {
    has kind: str = "puff",
        reach: float = 11.0,
        speed: float = 3.6,
        health: int = 2,
        guards: str = "";
}

node Crystal(Component) {
    has holds: str = "",
        blows: int = 3;
}

node Bell(Component) {
    has holds: str = "",
        seconds: float = 12.0;
}

node Piece(Component) {
    has of: str = "";
}

node Spring(Component) {
    has rise: float = 9.0;
}

node Talk(Component) {
    has said: str = "",
        reach: float = 4.0;
}

node Gate(Component) {
    has moons: int = 20;
}

node Tyrant(Component) {
    has health: int = 34,
        arena: float = 23.0,
        holds: str = "";
}

sem Gift.skill = "What the hero can do from then on: dash, claws or wings.";
sem Foe.kind = "How it fights: puff, hopper, floater or brute.";
sem Foe.reach = "How near the hero comes before it gives chase, in metres.";
sem Foe.speed = "Metres a second.";
sem Foe.health = "How many blows it takes.";
sem Foe.guards = "The moon of this scene that shows when all its guards are beaten.";
sem Crystal.holds = "The moon of this scene that is shut in it.";
sem Crystal.blows = "How many blows break it.";
sem Bell.holds = "The moon of this scene that shows for a while when it is struck.";
sem Bell.seconds = "How long the moon stays.";
sem Piece.of = "The moon of this scene that shows when all its pieces are found.";
sem Spring.rise = "How high it throws the hero, in metres.";
sem Talk.said = "What it says to a hero who comes near.";
sem Talk.reach = "How near that is, in metres.";
sem Gate.moons = "How many moons open it.";
sem Tyrant.health = "How many blows it takes.";
sem Tyrant.arena = "How far from its place it fights, in metres.";
sem Tyrant.holds = "The moon of this scene that shows when it is beaten.";
