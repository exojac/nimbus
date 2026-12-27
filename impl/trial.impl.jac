impl played -> tuple[Nimbus, Hero, Trial] {
    rules = Nimbus();
    trial = Trial(rules, world, KEYS);
    trial.play(10);
    hero = rules.hero;
    assert hero is not None;
    return (rules, hero, trial);
}

impl stand(game: Nimbus, trial: Trial, at: tuple[float, float, float], yaw: float) {
    hero = game.hero;
    assert hero is not None;
    hero.run.facing = yaw;
    hero.settle(at, math.radians(yaw));
    (game.waiting, game.waited, hero.solid) = (True, 0.0, [at]);
    assert trial.until(
        lambda -> bool { return not game.waiting; }, 600
    ), f"no ground at {at}";
}

impl crossed(skills: set[str], west: bool) -> bool {
    (game, hero, trial) = played();
    game.tale.skills = skills;
    side = -1.0 if west else 1.0;
    for wait_dash in [16, 24, 32, 38] {
        for first in [205.6, 206.2, 206.7] {
            stand(game, trial, (side * 185.0, 10.4, 0.0), 90.0 * side);
            trial.play(20);
            trial.until(
                lambda -> bool { return abs(hero.run.at[0]) > first; },
                240,
                [],
                (0.0, 1.0),
            );
            leapt = 0;
            for k in range(120) {
                held = ["jump"];
                if k == wait_dash {
                    held = ["dash"];
                } elif k == 0 or wait_dash < k < wait_dash + 16 {
                    held = [];
                }
                trial.play(1, held, (0.0, 1.0));
                leapt += 1;
                if hero.run.at[1] < 5.0 {
                    break;
                }
            }
            if hero.run.at[1] > 8.0 and abs(hero.run.at[0]) > 216.0 {
                return True;
            }
        }
    }
    return False;
}

impl gathered(land: str, at: tuple[float, float, float]) -> list[str] {
    (game, hero, trial) = played();
    stand(game, trial, at, 0.0);
    lost: list[str] = [];
    ids = [
        id
        for id in game.finds.at
        if id.startswith(f"{land}/moon") or id.startswith(f"{land}/heart")
    ];
    for id in sorted(ids) {
        (x, y, z) = game.finds.at[id];
        name = trial.stage.actors[id].name;
        game.finds.unlock(trial.stage, id);
        hero.hearts = 9;
        hero.settle((x, y - 0.7, z), 0.0);
        trial.play(3);
        if id not in game.tale.found {
            lost.append(f"{name} not taken at {x:.0f} {y:.1f} {z:.0f}");
        }
        trial.play(40);
        (_, ny, _) = hero.run.at;
        if name != "The chimney of the hill"
            and (not -3.5 < ny - y < 1.5 or not hero.run.grounded)
        {
            lost.append(f"{name} at {y:.1f}, the hero ends at {ny:.1f}");
        }
    }
    kept = len([id for id in ids if "/moon" in id]);
    if kept != MOONS[land] {
        lost.append(f"{kept} moons in {land}, not {MOONS[land]}");
    }
    return lost;
}

impl wandered(at: tuple[float, float, float], seed: int) {
    (game, hero, trial) = played();
    game.tale.skills = {"dash", "claws", "wings"};
    stand(game, trial, at, 0.0);
    dice = random.Random(seed);
    names = ["jump", "dash", "strike", "slam", "heal", "use"];
    for k in range(80) {
        held = [name for name in names if dice.random() < 0.3];
        trial.play(20, held, (dice.uniform(-1.0, 1.0), dice.uniform(-0.4, 1.0)));
        assert hero.run.at[1] > -10.0, f"at {hero.run.at} after {trial.tick} steps";
    }
}
