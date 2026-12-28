glob SIZES: dict[str, tuple[float, float]] = {
    "puff": (0.45, 0.95),
    "hopper": (0.5, 1.0),
    "floater": (0.45, 1.0),
    "brute": (0.9, 2.2),
};

def sibling(id: str, name: str) -> str {
    cut = id.rfind("/");
    return id[:cut + 1] + name;
}

impl Foes.arrive(stage: Stage, actors: list[Actor]) {
    for actor in actors {
        if "Foe" not in actor.parts {
            continue;
        }
        habit = actor.parts["Foe"];
        (wide, tall) = SIZES[habit.kind];
        self.beasts[actor.id] = Beast(
            actor.id,
            habit.kind,
            actor.at,
            habit.reach,
            habit.speed,
            habit.health,
            habit.health,
            sibling(actor.id, habit.guards) if habit.guards else "",
            stage.runner(actor.id, wide, tall),
        );
    }
}

impl Foes.leave(ids: list[str]) {
    for id in ids {
        beast = self.beasts.pop(id, None);
        if beast is not None {
            beast.run.close();
        }
    }
}

impl Foes.guarded(moon: str) -> bool {
    for beast in self.beasts.values() {
        if beast.guards == moon and not beast.gone {
            return True;
        }
    }
    return False;
}

impl Foes.wake(stage: Stage) {
    for beast in self.beasts.values() {
        if beast.gone {
            stage.show(beast.id);
        }
        (beast.gone, beast.health, beast.mood, beast.left) = (
            False,
            beast.full,
            "rest",
            1.0,
        );
        beast.run.place(beast.home);
    }
}

impl Foes.step(stage: Stage, hero: Hero, orbs: Orbs) {
    self.clock += STEP;
    for beast in list(self.beasts.values()) {
        if beast.gone or math.dist(beast.run.at, hero.run.at) > 70.0 {
            continue;
        }
        run = beast.run;
        beast.left -= STEP;
        beast.flash = max(0.0, beast.flash - STEP);
        run.speed = beast.speed;
        wish = (0.0, 0.0);
        if beast.mood == "back" {
            wish = retreat(beast, hero);
        } elif beast.kind == "puff" {
            wish = self.puff(beast, hero);
        } elif beast.kind == "hopper" {
            wish = self.hopper(stage, beast, hero);
        } elif beast.kind == "floater" {
            wish = self.floater(stage, beast, hero, orbs);
        } else {
            wish = self.brute(stage, beast, hero);
        }
        run.run(wish, STEP, False, False);
        (x, y, z) = run.at;
        (yaw, tip) = (run.facing, 0.0);
        if beast.mood != "rest" or beast.kind == "floater" {
            yaw = math.degrees(math.atan2(beast.aim[0], beast.aim[1]));
        }
        size = (1.0, 1.0, 1.0);
        if beast.kind == "puff" {
            y += abs(math.sin(self.clock * 9.0 + beast.home[0])) * 0.14;
        } elif beast.kind == "floater" {
            y += 1.3 + 0.25 * math.sin(self.clock * 2.2 + beast.home[0]);
        } elif beast.mood == "crouch" {
            size = (1.15, 0.72, 1.15);
        } elif beast.mood == "draw" {
            tip = -22.0;
        } elif beast.mood == "charge" {
            tip = 20.0;
        }
        if beast.flash > 0.0 {
            give = min(1.0, beast.flash * 5.0) * 0.3;
            size = (
                size[0] * (1.0 + give),
                size[1] * (1.0 - give),
                size[2] * (1.0 + give),
            );
        }
        stage.place(beast.id, (x, y, z), (yaw, tip, 0.0), size);
        self.paint(stage, beast);
        self.touch(stage, beast, hero);
        if y < -6.0 {
            run.place(beast.home);
        }
    }
}

def toward(beast: Beast, hero: Hero) -> tuple[float, float, float] {
    (dx, dz) = (hero.run.at[0] - beast.run.at[0], hero.run.at[2] - beast.run.at[2]);
    near = math.hypot(dx, dz);
    long = max(0.1, near);
    return (dx / long, dz / long, near);
}

def retreat(beast: Beast, hero: Hero) -> tuple[float, float] {
    (x, z, near) = toward(beast, hero);
    if beast.left <= 0.0 {
        (beast.mood, beast.left) = ("rest", 0.4);
    }
    beast.aim = (x, z);
    return (-x * 0.6, -z * 0.6) if near < 5.0 else (0.0, 0.0);
}

def stroll(beast: Beast, clock: float) -> tuple[float, float] {
    turn = clock * 0.6 + beast.home[0];
    dx = beast.home[0] + 3.0 * math.sin(turn) - beast.run.at[0];
    dz = beast.home[2] + 3.0 * math.cos(turn) - beast.run.at[2];
    long = max(1.0, math.hypot(dx, dz)) * 1.6;
    return (dx / long, dz / long);
}

def roused(beast: Beast, hero: Hero, near: float) -> bool {
    if hero.down > 0.0 or hero.resting {
        return False;
    }
    away = math.dist(beast.home, hero.run.at);
    return near < beast.reach
        and away < beast.reach * 2.2
        and abs(hero.run.at[1] - beast.run.at[1]) < 7.0;
}

impl Foes.puff(beast: Beast, hero: Hero) -> tuple[float, float] {
    (x, z, near) = toward(beast, hero);
    if not roused(beast, hero, near) {
        return stroll(beast, self.clock);
    }
    return (x, z);
}

impl Foes.hopper(stage: Stage, beast: Beast, hero: Hero) -> tuple[float, float] {
    (x, z, near) = toward(beast, hero);
    if beast.mood == "crouch" {
        if beast.left <= 0.0 {
            beast.run.leap(2.4);
            rate = min(9.0, near * 1.5);
            rise = beast.run.velocity[1];
            beast.run.push((beast.aim[0] * rate, rise, beast.aim[1] * rate), 0.05);
            (beast.mood, beast.left) = ("leap", 0.9);
            stage.tone(240.0, 460.0, 0.12, "square", 0.03);
        }
        return (0.0, 0.0);
    }
    if beast.mood == "leap" {
        if beast.run.grounded and beast.left < 0.6 or beast.left < -1.0 {
            (beast.mood, beast.left) = ("rest", 0.9);
        }
        return beast.aim;
    }
    if not roused(beast, hero, near) {
        return stroll(beast, self.clock);
    }
    if beast.left <= 0.0 and near < 8.0 {
        (beast.mood, beast.left, beast.aim) = ("crouch", 0.38, (x, z));
        return (0.0, 0.0);
    }
    return (x * 0.7, z * 0.7);
}

impl Foes.floater(
    stage: Stage, beast: Beast, hero: Hero, orbs: Orbs
) -> tuple[float, float] {
    (x, z, near) = toward(beast, hero);
    if not roused(beast, hero, near) {
        beast.mood = "rest";
        return stroll(beast, self.clock);
    }
    beast.aim = (x, z);
    if beast.mood == "draw" {
        if beast.left <= 0.0 {
            (bx, low, bz) = beast.run.at;
            (hx, hy, hz) = hero.run.at;
            orbs.throw(stage, (bx, low + 2.0, bz), (hx, hy + 0.7, hz), 9.5);
            (beast.mood, beast.left) = ("rest", 2.2);
        }
        return (0.0, 0.0);
    }
    if beast.left <= 0.0 {
        (beast.mood, beast.left) = ("draw", 0.55);
    }
    if near < 5.5 {
        return (-x, -z);
    }
    return (x * 0.7, z * 0.7) if near > 8.0 else (z * 0.5, -x * 0.5);
}

impl Foes.brute(stage: Stage, beast: Beast, hero: Hero) -> tuple[float, float] {
    (x, z, near) = toward(beast, hero);
    if beast.mood == "draw" {
        if beast.left <= 0.0 {
            (beast.mood, beast.left) = ("charge", 0.55);
            beast.run.push((beast.aim[0] * 14.0, 0.0, beast.aim[1] * 14.0), 0.5);
            stage.tone(180.0, 70.0, 0.4, "sawtooth", 0.08);
        } elif beast.left > 0.25 {
            beast.aim = (x, z);
        }
        return (0.0, 0.0);
    }
    if beast.mood == "charge" {
        if beast.left <= 0.0 {
            (beast.mood, beast.left) = ("spent", 1.1);
        }
        return beast.aim;
    }
    if beast.mood == "spent" {
        if beast.left <= 0.0 {
            (beast.mood, beast.left) = ("rest", 0.4);
        }
        return (0.0, 0.0);
    }
    if not roused(beast, hero, near) {
        return stroll(beast, self.clock);
    }
    if near < 6.5 and beast.left <= 0.0 {
        (beast.mood, beast.left, beast.aim) = ("draw", 0.7, (x, z));
        stage.tone(90.0, 150.0, 0.5, "triangle", 0.14);
        return (0.0, 0.0);
    }
    return (x, z);
}

impl Foes.touch(stage: Stage, beast: Beast, hero: Hero) {
    run = hero.run;
    (wide, tall) = SIZES[beast.kind];
    base = beast.run.at[1] + (1.3 if beast.kind == "floater" else 0.0);
    near = math.hypot(run.at[0] - beast.run.at[0], run.at[2] - beast.run.at[2]);
    gap = run.at[1] - base;
    if near > wide + 0.42 or not -1.1 < gap < tall + 0.2 {
        return;
    }
    if beast.kind in ["puff", "floater"]
        and run.velocity[1] < -1.0
        and gap > tall * 0.35
    {
        slammed = hero.slamming > 0.0;
        hero.bounce(stage, 2.2);
        self.wound(stage, beast, 3 if slammed else 2, run.at);
        hero.light = min(LIGHT, hero.light + 1);
        return;
    }
    if hero.slamming > 0.0 {
        return;
    }
    before = hero.hearts;
    hero.hurt(stage, beast.run.at, 2 if beast.mood == "charge" else 1);
    if hero.hearts < before and beast.kind != "brute" {
        (beast.mood, beast.left) = ("back", 1.8);
    }
}

impl Foes.struck(stage: Stage, blow: Blow, source: tuple[float, float, float]) -> int {
    count = 0;
    for beast in list(self.beasts.values()) {
        if beast.gone {
            continue;
        }
        (wide, tall) = SIZES[beast.kind];
        (x, y, z) = beast.run.at;
        y += 1.3 if beast.kind == "floater" else 0.0;
        level = max(y, min(y + tall, blow.at[1]));
        if math.dist((x, level, z), blow.at) < blow.reach + wide * 0.6 {
            self.wound(stage, beast, blow.power, source);
            count += 1;
        }
    }
    return count;
}

impl Foes.wound(
    stage: Stage, beast: Beast, power: int, source: tuple[float, float, float]
) {
    beast.health -= power;
    beast.flash = 0.12;
    (x, y, z) = beast.run.at;
    if beast.health <= 0 {
        beast.gone = True;
        self.beaten += 1;
        stage.hide(beast.id);
        stage.puff(stage.effect("burst"), (x, y + 0.8, z));
        stage.tone(300.0, 60.0, 0.25, "triangle", 0.15);
        return;
    }
    stage.tone(420.0, 190.0, 0.1, "square", 0.05);
    if beast.kind != "brute" {
        (dx, dz) = (x - source[0], z - source[2]);
        long = max(0.1, math.hypot(dx, dz));
        beast.run.push((dx / long * 10.0, 2.0, dz / long * 10.0), 0.12);
        (beast.mood, beast.left) = ("rest", max(beast.left, 0.5));
    }
}

impl Foes.paint(stage: Stage, beast: Beast) {
    coat = "hit"
        if beast.flash > 0.0
        else "aim" if beast.mood in ["draw", "crouch"] else "";
    if coat == beast.coated {
        return;
    }
    beast.coated = coat;
    if coat == "hit" {
        stage.paint(beast.id, Coat(1.0, 1.0, 1.0, emission=0.45, amount=0.65));
    } elif coat == "aim" {
        stage.paint(beast.id, Coat(1.0, 0.3, 0.15, emission=0.7, amount=0.45));
    } else {
        stage.paint(beast.id, None);
    }
}
