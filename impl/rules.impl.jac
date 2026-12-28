impl Nimbus.spot(stage: Stage) -> tuple[float, float, float, float] {
    at = self.tale.benches.get(self.tale.home, []);
    if len(at) == 4 {
        return (at[0], at[1], at[2], at[3]);
    }
    (x, y, z) = stage.actors["hero"].at;
    return (x, y, z, 0.0);
}

impl Nimbus.begin(stage: Stage) {
    (self.tale, self.foes, self.orbs) = (Tale(), Foes(), Orbs());
    (self.boss, self.finds, self.screen) = (Boss(), Finds(), Screen());
    self.tale.load(stage);
    (self.mood, self.land, self.calm, self.glow) = (None, "", 0.0, Glow());
    self.tracks = Tracks();
    self.tracks.begin(stage);
    if self.level is not None {
        auto = self.tale.picture == "auto";
        self.level.eases = auto;
        self.level.quality = "high" if auto else self.tale.picture;
    }
    (self.sailed, self.cloud, self.aboard) = (0.0, FERRY[0], False);
    hero = Hero(stage.runner("hero", radius=0.34, height=1.3));
    hero.hearts = self.tale.most();
    self.hero = hero;
    self.start_at(stage, hero);
    self.arrive(stage, list(stage.actors.values()));
}

impl Nimbus.start_at(stage: Stage, hero: Hero) {
    (x, y, z, yaw) = self.spot(stage);
    hero.run.facing = yaw;
    hero.settle((x, y, z), math.radians(yaw));
    hero.solid = [(x, y, z)];
    (self.waiting, self.waited, self.fade) = (True, 0.0, 1.0);
    (self.mood, self.calm) = (None, 0.0);
}

impl Nimbus.arrive(stage: Stage, actors: list[Actor]) {
    self.foes.arrive(stage, actors);
    self.finds.arrive(stage, actors, self.tale);
    self.boss.arrive(stage, actors, self.tale.won);
    self.glow.arrive(stage, actors);
}

impl Nimbus.leave(stage: Stage, ids: list[str]) {
    self.foes.leave(ids);
    self.finds.leave(ids);
    self.boss.leave(ids);
}

impl Nimbus.tick(stage: Stage, pad: Pad) {
    hero = self.hero;
    if hero is None {
        return;
    }
    if self.waiting {
        self.waited += STEP;
        (x, y, z) = hero.run.at;
        ground = stage.below((x, y + 1.0, z), 60.0);
        stage.place("hero", hero.run.at, (hero.run.facing, 0.0, 0.0));
        hero.follow(stage);
        self.region(stage, hero);
        self.waiting = ground is None and self.waited < 20.0;
        return;
    }
    if self.still > 0.0 and not pad.pressed("jump") and not pad.pressed("dash") {
        self.still -= STEP;
        hero.follow(stage);
        return;
    }
    self.tale.pass_time();
    self.picture(stage, pad);
    if hero.down > 0.0 {
        hero.down -= STEP;
        self.fade = min(1.0, max(0.0, 1.2 - hero.down));
        if hero.down <= 0.0 {
            hero.down = 0.0;
            hero.hearts = self.tale.most();
            (hero.light, hero.safe) = (0, 1.0);
            self.orbs.clear(stage);
            self.boss.reset(stage);
            self.foes.wake(stage);
            self.finds.wake(stage);
            self.start_at(stage, hero);
        }
    } else {
        self.fade = max(0.0, self.fade - STEP * 1.8);
    }
    rested = hero.resting;
    was = self.cloud;
    self.sail(stage);
    hero.step(stage, pad, self.tale);
    self.carry(stage, hero, was);
    hero.camera.idle = hero.camera.idle and not self.aboard;
    self.strikes(stage, hero);
    self.foes.step(stage, hero, self.orbs);
    self.boss.step(stage, hero, self.orbs);
    fights = self.boss.awake();
    (x, y, z) = self.boss.at;
    hero.bulk = (x, y + 2.8, z, 4.0 if fights else 0.0);
    self.orbs.step(stage, hero);
    self.finds.step(stage, hero, self.foes, self.tale, pad);
    if hero.resting and not rested {
        self.foes.wake(stage);
        self.finds.wake(stage);
    }
    if self.boss.beaten and not self.tale.won {
        self.tale.won = True;
        self.tale.tell("The storm is over", "The last moons are yours to find", 7.0);
        self.tale.keep(stage);
    }
    self.travel(stage, hero, pad);
    self.gates(stage, hero);
    self.region(stage, hero);
    hero.follow(stage);
}

impl Nimbus.strikes(stage: Stage, hero: Hero) {
    blow = hero.blow;
    if blow is None {
        return;
    }
    count = self.foes.struck(stage, blow, hero.run.at)
        + self.boss.struck(stage, blow)
        + self.orbs.struck(stage, blow)
        + self.finds.struck(stage, blow);
    hero.connect(stage, count);
    if count > 0 {
        self.still = 0.035 + 0.03 * blow.power;
    }
}

impl Nimbus.travel(stage: Stage, hero: Hero, pad: Pad) {
    if not hero.resting or not pad.pressed("travel") {
        return;
    }
    names = sorted(self.tale.benches.keys());
    if len(names) < 2 {
        return;
    }
    k = names.index(self.tale.home) if self.tale.home in names else 0;
    self.tale.home = names[(k + 1) % len(names)];
    self.tale.keep(stage);
    hero.resting = False;
    stage.tone(400.0, 900.0, 0.4, "sine", 0.12);
    self.start_at(stage, hero);
}

impl Nimbus.gates(stage: Stage, hero: Hero) {
    gates = stage.having("Gate");
    if not gates {
        return;
    }
    gate = gates[0];
    if not self.tale.opened
        and self.tale.moons() >= gate.parts["Gate"].moons
        and math.dist(gate.at, hero.run.at) < 16.0
    {
        self.tale.opened = True;
        self.tale.tell(
            "The Moon Gate wakes", "Step on the cloud, and ride to the Storm Crown", 6.0
        );
        stage.sound("gift");
        stage.puff(stage.effect("burst"), (gate.at[0], gate.at[1] + 6.0, gate.at[2]));
        self.tale.keep(stage);
    }
}

impl Nimbus.sail(stage: Stage) {
    if self.tale.opened {
        self.sailed += STEP;
    }
    t = self.sailed % 48.0;
    k = 0.0
        if t < 6.0
        else (t - 6.0) / 15.0 if t < 21.0 else 1.0 if t < 30.0 else (48.0 - t) / 18.0;
    k = k * k * (3.0 - 2.0 * k);
    ((ax, ay, az), (bx, top, bz)) = (FERRY[0], FERRY[1]);
    self.cloud = (ax + (bx - ax) * k, ay + (top - ay) * k, az + (bz - az) * k);
    stage.place("ferry", self.cloud);
}

impl Nimbus.carry(stage: Stage, hero: Hero, was: tuple[float, float, float]) {
    run = hero.run;
    on = run.grounded and stage.who(run.floor) == "ferry";
    if self.aboard and not on and not run.leapt and was != self.cloud {
        (x, y, z) = self.cloud;
        off = math.hypot(run.at[0] - x, run.at[2] - z);
        if off < 3.4 and abs(run.at[1] - y) < 1.2 {
            (rx, _, rz) = run.at;
            (vx, _, vz) = run.velocity;
            run.place((rx + x - was[0], y + 0.1, rz + z - was[2]));
            run.velocity = (vx, 0.0, vz);
            on = True;
        }
    }
    self.aboard = on;
}

impl Nimbus.picture(stage: Stage, pad: Pad) {
    if not pad.pressed("picture") {
        return;
    }
    k = PICTURES.index(self.tale.picture);
    self.tale.picture = PICTURES[(k + 1) % len(PICTURES)];
    if self.level is not None {
        auto = self.tale.picture == "auto";
        self.level.eases = auto;
        self.level.quality = "high" if auto else self.tale.picture;
    }
    self.tale.tell("", f"Picture: {self.tale.picture}", 2.0);
    self.tale.keep(stage);
}

impl Nimbus.region(stage: Stage, hero: Hero) {
    best = nearest(hero.run.at);
    mood = self.mood;
    mood = mood.mixed(best.mood, 0.02) if mood is not None else best.mood;
    self.mood = mood;
    still = 1.0 if hero.resting or self.finds.talk.count("|") > 0 else 0.0;
    self.calm += (still - self.calm) * 0.05;
    self.glow.step(stage, hero, mood);
    self.tracks.step(stage, hero, best.key);
    stage.music("boss" if self.boss.awake() else best.music, 0.4);
    if self.land != best.key and not self.waiting and hero.run.grounded {
        self.land = best.key;
        self.tale.tell(best.name, best.under, 4.5);
        if best.key not in self.tale.lands {
            self.tale.lands.add(best.key);
            self.tale.keep(stage);
        }
    }
}

impl Nimbus.eye -> Perspective {
    hero = self.hero;
    if hero is None {
        return Perspective(0.0, 10.0, 0.0);
    }
    return hero.eye();
}

impl Nimbus.sun -> Sun {
    return self.mood.sun if self.mood is not None else super.sun();
}

impl Nimbus.air(scene: Air) -> Air {
    return self.mood.air if self.mood is not None else scene;
}

impl Nimbus.look -> Look {
    (hero, mood) = (self.hero, self.mood);
    if hero is None or mood is None {
        return Look();
    }
    look = mood.look.mixed(mood.look, 0.0);
    flash = self.glow.flash * mood.storm;
    look.exposure *= (1.0 + 0.15 * flash) * (1.0 + 0.25 * self.glow.shelter);
    if self.calm > 0.01 {
        (x, y, z) = hero.run.at;
        seen = self.eye();
        look.focus = max(0.5, math.dist((seen.x, seen.y, seen.z), (x, y + 0.8, z)));
        look.aperture = 0.09 * self.calm;
        look.vignette = min(1.0, look.vignette + 0.18 * self.calm);
        look.warmth = min(1.0, look.warmth + 0.06 * self.calm);
    }
    if hero.dashing > 0.0 or hero.slamming > 0.2 {
        look.shutter = 0.9;
    }
    hurt = max(0.0, hero.safe - 0.7) / 0.6 if hero.shake > 0.0 else 0.0;
    if hurt > 0.0 {
        look.saturation *= 1.0 - 0.6 * min(1.0, hurt);
        look.vignette = min(1.0, look.vignette + 0.35 * min(1.0, hurt));
    }
    return look;
}

impl Nimbus.treads -> list[tuple[float, float, float, float]] {
    hero = self.hero;
    if hero is None {
        return [];
    }
    (x, y, z) = hero.run.at;
    near = sorted([
        (math.dist(beast.run.at, (x, y, z)), *beast.run.at, beast.run.radius + 0.6)
        for beast in self.foes.beasts.values()
        if not beast.gone
    ]);
    return [(x, y, z, 0.95 + hero.press)] + [
        (a, b, c, wide)
        for (_, a, b, c, wide) in near[:3]
    ];
}

impl Nimbus.aim -> tuple[str, float, float] {
    tale = self.tale;
    if "dash" not in tale.skills {
        return ("Find the shrine in the hollow mountain", -84.0, 76.0);
    }
    if "claws" not in tale.skills {
        return ("Dash over the broken bridge to the Amber Dunes", 430.0, 60.0);
    }
    if "wings" not in tale.skills {
        return ("Climb the ice wall in the north to Frostpeak", 0.0, 470.0);
    }
    if not tale.opened {
        left = DOOR - tale.moons();
        if left > 0 {
            return (
                f"Find {left} more moon{'s' if left != 1 else ''} for the Moon Gate",
                0.0,
                0.0,
            );
        }
        return ("Wake the Moon Gate in Clover Vale", 0.0, 0.0);
    }
    if not tale.won {
        return ("Ride the cloud to the Storm Crown", 120.0, 130.0);
    }
    left = sum(MOONS.values()) - tale.moons();
    if left > 0 {
        return (f"Find the last {left} moons", 0.0, 0.0);
    }
    return ("Every moon is found", 0.0, 0.0);
}

impl Nimbus.goal -> str {
    return self.aim()[0];
}

impl Nimbus.hud(panel: Panel) {
    hero = self.hero;
    if hero is None {
        return;
    }
    screen = self.screen;
    (said, gx, gz) = self.aim();
    (dx, dz) = (gx - hero.run.at[0], gz - hero.run.at[2]);
    screen.goal = said;
    screen.away = math.hypot(dx, dz);
    screen.bearing = math.atan2(dx, dz) - self.eye().yaw;
    screen.shade = self.fade;
    screen.boss = self.boss.health / self.boss.full if self.boss.awake() else 0.0;
    screen.talk = self.finds.talk;
    if hero.resting {
        screen.talk = "Move to stand up|Press T to travel to another bench"
            if len(self.tale.benches) > 1
            else "Move to stand up";
        screen.talk += f"|Press V for the picture: {self.tale.picture}";
    }
    screen.all_moons = sum(MOONS.values());
    screen.hint = "WASD run   Space jump   Click strike   C slam   Mouse looks"
        if self.tale.clock < 14.0
        else "";
    screen.draw(panel, hero, self.tale);
}
