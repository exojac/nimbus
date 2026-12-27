test "a tap hops, a hold leaps, and the third leap is the highest" {
    (game, hero, trial) = played();
    stand(game, trial, (0.0, 10.4, 170.0), 0.0);
    trial.play(20);
    tops: list[float] = [];
    for held in [3, 40, 40, 40] {
        (floor, top) = (hero.run.at[1], 0.0);
        for k in range(100) {
            trial.play(1, ["jump"] if k < held else [], (0.0, 1.0));
            top = max(top, hero.run.at[1] - floor);
            if k > 6 and hero.run.grounded {
                break;
            }
        }
        tops.append(round(top, 2));
        trial.play(30 if held == 3 else 2, [], (0.0, 1.0));
    }
    assert tops[0] < 1.8 and 2.3 < tops[1] < tops[2] < tops[3], str(tops);
}

test "the shrine gives the dash" {
    (game, hero, trial) = played();
    stand(game, trial, (-84.0, 12.0, 70.0), 0.0);
    assert trial.until(
        lambda -> bool { return "dash" in game.tale.skills; }, 400, ["jump"], (0.0, 0.7)
    ), str(hero.run.at);
}

test "the east gap needs the dash" {
    assert not crossed(set(), False);
}

test "the dash crosses the east gap" {
    assert crossed({"dash"}, False);
}

test "the west gap needs more than the dash" {
    assert not crossed({"dash"}, True);
}

test "dash and wings cross the west gap" {
    assert crossed({"dash", "wings"}, True);
}

test "the ice wall stops a hero without claws" {
    (game, hero, trial) = played();
    stand(game, trial, (0.0, 14.0, 285.0), 0.0);
    for k in range(30) {
        trial.play(16, ["jump"], (0.0, 1.0));
        trial.play(2, [], (0.0, 1.0));
    }
    assert hero.run.at[1] < 19.0, str(hero.run.at);
}

test "claws climb the ice wall" {
    (game, hero, trial) = played();
    game.tale.skills = {"dash", "claws"};
    stand(game, trial, (0.0, 14.0, 285.0), 0.0);
    for k in range(40) {
        trial.play(20, ["jump"], (0.0, 1.0));
        trial.play(2, [], (0.0, 1.0));
        if hero.run.at[2] > 304.0 {
            break;
        }
    }
    assert hero.run.at[1] > 19.0 and hero.run.at[2] > 300.0, str(hero.run.at);
}

test "every moon of Clover Vale can be taken" {
    lost = gathered("vale", (0.0, 14.0, 0.0));
    assert not lost, "; ".join(lost);
}

test "every moon of the Amber Dunes can be taken" {
    lost = gathered("dunes", (430.0, 14.0, 0.0));
    assert not lost, "; ".join(lost);
}

test "every moon of Frostpeak can be taken" {
    lost = gathered("frost", (0.0, 40.0, 420.0));
    assert not lost, "; ".join(lost);
}

test "every moon of Gloomwood can be taken" {
    lost = gathered("gloom", (-430.0, 20.0, 0.0));
    assert not lost, "; ".join(lost);
}

test "every moon of the Storm Crown can be taken" {
    lost = gathered("crown", (120.0, 124.0, 46.0));
    assert not lost, "; ".join(lost);
}

test "claws and wings wait on their shrines" {
    (game, hero, trial) = played();
    for (land, at, skill) in [
        ("dunes", (416.0, 28.0, 62.0), "claws"),
        ("frost", (38.0, 68.0, 478.0), "wings"),
    ] {
        stand(game, trial, at, 0.0);
        gift = trial.stage.actors[f"{land}/{skill}"].at;
        assert trial.until(
            lambda -> bool { return skill in game.tale.skills; },
            300,
            ["jump"],
            (0.0, 0.6),
        ), f"{skill} at {gift}, hero {hero.run.at}";
    }
}

test "a puff hurts, and two blows beat it" {
    (game, hero, trial) = played();
    stand(game, trial, (0.0, 10.0, -50.0), 0.0);
    puff = game.foes.beasts["vale/puff-5"];
    (x, y, z) = puff.run.at;
    hero.settle((x, y, z - 0.6), 0.0);
    trial.play(10);
    assert hero.hearts == 4;
    for k in range(20) {
        (x, y, z) = puff.run.at;
        hero.settle((x, y, z - 1.6), 0.0);
        hero.run.facing = 0.0;
        trial.play(1, ["strike"]);
        trial.play(20);
        if puff.gone {
            break;
        }
    }
    assert puff.gone and hero.light >= 2;
}

test "a puff that lands a hit backs away for a moment" {
    (game, hero, trial) = played();
    stand(game, trial, (0.0, 10.0, -50.0), 0.0);
    puff = game.foes.beasts["vale/puff-5"];
    (x, y, z) = puff.run.at;
    hero.settle((x, y, z - 0.6), 0.0);
    trial.play(10);
    assert hero.hearts == 4 and puff.mood == "back";
    trial.play(90);
    assert hero.hearts == 4;
    trial.play(500);
    assert hero.hearts >= 1;
}

test "light heals" {
    (game, hero, trial) = played();
    stand(game, trial, (0.0, 14.0, 0.0), 0.0);
    (hero.hearts, hero.light) = (2, 6);
    trial.play(20);
    trial.play(55, ["heal"]);
    assert hero.hearts == 3 and hero.light == 3;
}

test "a crystal breaks and gives its moon" {
    (game, hero, trial) = played();
    stand(game, trial, (0.0, 14.0, 0.0), 0.0);
    (x, y, z) = game.finds.at["vale/moon-4"];
    hero.settle((x, y - 0.5, z - 2.2), 0.0);
    hero.run.facing = 0.0;
    for k in range(3) {
        trial.play(1, ["strike"]);
        trial.play(25);
    }
    assert "vale/moon-4" not in game.finds.shut;
}

test "beaten guards give up their moon" {
    (game, hero, trial) = played();
    stand(game, trial, (40.0, 14.0, 60.0), 0.0);
    assert "vale/moon-5" in game.finds.shut;
    for beast in game.foes.beasts.values() {
        if beast.guards == "vale/moon-5" {
            game.foes.wound(trial.stage, beast, 9, hero.run.at);
        }
    }
    trial.play(3);
    assert "vale/moon-5" not in game.finds.shut;
}

test "a bell shows its moon for a while" {
    (game, hero, trial) = played();
    stand(game, trial, (-24.0, 14.0, -114.0), 0.0);
    hero.run.facing = 0.0;
    trial.play(30);
    trial.play(1, ["strike"]);
    trial.play(5);
    lock = game.finds.locks["vale/bell-1"];
    assert lock.moon not in game.finds.shut, str(hero.run.at);
    trial.play(int(lock.seconds * 60.0) + 10);
    assert lock.moon in game.finds.shut;
}

test "a hero who falls wakes at the last bench, with what was earned" {
    (game, hero, trial) = played();
    stand(game, trial, (11.0, 12.0, -96.0), 0.0);
    trial.play(30);
    trial.play(1, ["use"]);
    trial.play(5);
    assert hero.resting
        and game.tale.home == "vale/bench-1", f"{hero.run.at} {game.tale.home}";
    trial.play(10, [], (0.0, 1.0));
    game.tale.found.add("vale/moon-1");
    stand(game, trial, (0.0, 14.0, 0.0), 0.0);
    hero.hearts = 1;
    hero.safe = 0.0;
    hero.hurt(trial.stage, (0.0, 12.0, 1.0));
    trial.play(200);
    assert hero.hearts == 5 and math.dist(hero.run.at, (11.0, 6.0, -94.0)) < 4.0, str(
        hero.run.at
    );
    assert "vale/moon-1" in game.tale.found;
}

test "a bench in another kingdom is where the next visit begins" {
    (game, hero, trial) = played();
    stand(game, trial, (430.0, 14.0, 0.0), 0.0);
    (x, y, z) = trial.stage.actors["dunes/bench-2"].at;
    hero.settle((x, y + 0.5, z - 1.4), 0.0);
    game.tale.skills.add("dash");
    trial.play(30);
    trial.play(1, ["use"]);
    trial.play(5);
    assert hero.resting;
    trial.restart();
    trial.play(400);
    again = game.hero;
    assert again is not None;
    assert not game.waiting and math.dist(again.run.at, (x, y, z)) < 4.0, str(
        again.run.at
    );
    assert "dash" in game.tale.skills;
}

test "the lake holds a swimmer, and the deep sea does not" {
    (game, hero, trial) = played();
    stand(game, trial, (50.0, 6.0, 30.0), 0.0);
    trial.play(90);
    assert hero.swimming and -1.3 < hero.run.at[1] < -0.4, str(hero.run.at);
    hearts = hero.hearts;
    trial.play(480);
    assert hero.hearts < hearts;
}

test "twenty moons wake the gate, and the cloud carries the hero to the crown" {
    (game, hero, trial) = played();
    stand(game, trial, (0.0, 15.0, -1.0), 0.0);
    trial.play(60);
    assert not game.tale.opened;
    for k in range(20) {
        game.tale.found.add(f"elsewhere/moon-{k}");
    }
    trial.play(60);
    assert game.tale.opened;
    came = trial.until(
        lambda -> bool { return hero.run.at[1] > 119.6 and hero.run.at[0] > 115.0; },
        1500,
    );
    assert came, f"{hero.run.at} {game.cloud}";
    trial.play(100, [], (0.0, 1.0));
    trial.play(60);
    assert hero.run.at[2] > 36.0 and hero.run.at[1] > 118.0, str(hero.run.at);
}

test "the way over the crown leads to the ring" {
    (game, hero, trial) = played();
    stand(game, trial, (120.0, 124.0, 130.0), 0.0);
    for (x, y, z) in [
        (120.0, 122.0, 46.0),
        (107.0, 124.0, 67.0),
        (124.0, 126.0, 83.0),
        (120.0, 126.0, 102.0),
    ] {
        hero.settle((x, y, z), 0.0);
        trial.play(60);
        assert hero.run.grounded
            and hero.run.at[1] > 117.0, f"{(x, y, z)} {hero.run.at}";
    }
}

test "the Thunderhead can be beaten, and then its moon is there" {
    (game, hero, trial) = played();
    stand(game, trial, (120.0, 124.5, 122.0), 0.0);
    trial.play(30);
    boss = game.boss;
    moods: set[str] = set();
    assert boss.awake();
    for k in range(700) {
        hero.hearts = 5;
        moods.add(boss.mood);
        (x, y, z) = boss.at;
        if boss.mood not in ["leap", "charge"] {
            hero.settle((x, y, z - 3.1), 0.0);
            hero.run.facing = 0.0;
        }
        trial.play(1, ["strike"]);
        trial.play(19);
        if boss.beaten {
            break;
        }
    }
    trial.play(5);
    assert boss.beaten and game.tale.won, f"{boss.health} {moods}";
    assert "crown/moon-1" not in game.finds.shut;
    assert {"draw", "leap", "rest"} <= moods, str(moods);
}

test "the Thunderhead beats a hero who stands still" {
    (game, hero, trial) = played();
    stand(game, trial, (120.0, 124.5, 122.0), 0.0);
    assert trial.until(lambda -> bool { return hero.down > 0.0; }, 3600);
    trial.play(200);
    assert not game.boss.awake() and hero.hearts == 5;
}

test "anyone at the keys is never lost under Clover Vale" {
    wandered((0.0, 14.0, -60.0), 7);
}

test "anyone at the keys is never lost under the Dunes" {
    wandered((430.0, 14.0, 0.0), 8);
}

test "anyone at the keys is never lost under Frostpeak" {
    wandered((0.0, 40.0, 420.0), 9);
}

test "anyone at the keys is never lost under Gloomwood" {
    wandered((-430.0, 20.0, 0.0), 10);
}

test "a hero rides the lift of the pillar stair" {
    (game, hero, trial) = played();
    stand(game, trial, (433.0, 26.0, 51.0), 0.0);
    trial.play(60);
    (low, high) = (100.0, 0.0);
    for k in range(700) {
        trial.play(1);
        (low, high) = (min(low, hero.run.at[1]), max(high, hero.run.at[1]));
    }
    assert high > 23.6 and low < 18.8 and low > 17.0, f"{low} {high} {hero.run.at}";
}
