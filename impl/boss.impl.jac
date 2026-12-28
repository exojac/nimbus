glob ACTS: dict[str, str] = {
    "rest": "idle",
    "draw": "draw",
    "leap": "leap",
    "aim": "aim",
    "charge": "charge",
    "roar": "roar",
    "volley": "volley",
    "stun": "stun",
    "end": "end",
};

impl Boss.arrive(stage: Stage, actors: list[Actor], beaten: bool) {
    for actor in actors {
        if "Tyrant" in actor.parts {
            habit = actor.parts["Tyrant"];
            (self.id, self.place, self.beaten) = (actor.id, actor.at, beaten);
            (self.full, self.arena) = (habit.health, habit.arena);
            self.reset(stage);
            if beaten {
                stage.hide(actor.id);
            }
        }
    }
}

impl Boss.leave(ids: list[str]) {
    if self.id in ids {
        (self.id, self.mood) = ("", "asleep");
    }
}

impl Boss.awake -> bool {
    return self.id != "" and not self.beaten and self.mood != "asleep";
}

impl Boss.phase -> int {
    return 1
        if self.health > self.full * 2 // 3
        else 2 if self.health > self.full // 3 else 3;
}

impl Boss.reset(stage: Stage) {
    (self.at, self.health, self.mood, self.left) = (
        self.place,
        self.full,
        "asleep",
        0.0,
    );
    (self.yaw, self.count, self.last, self.flash) = (180.0, 0, "", 0.0);
    self.dice = random.Random(4);
    if self.id and not self.beaten {
        stage.place(self.id, self.at, (self.yaw, 0.0, 0.0));
        stage.paint(self.id, None);
        stage.perform(self.id).cue("idle");
    }
}

impl Boss.enter(stage: Stage, mood: str, seconds: float) {
    (self.mood, self.left) = (mood, seconds);
    stage.perform(self.id).cue(ACTS[mood]);
}

impl Boss.choose(stage: Stage, hero: Hero) {
    moves = ["draw", "aim", "volley"]
        if self.phase() == 1
        else ["draw", "aim", "volley", "roar"];
    moves = [one for one in moves if one != self.last];
    move = self.dice.choice(moves);
    self.last = move;
    swift = [1.0, 0.85, 0.7][self.phase() - 1];
    if move == "draw" {
        self.count = self.phase();
        self.enter(stage, "draw", 0.75 * swift);
        stage.tone(110.0, 260.0, 0.6, "triangle", 0.16);
    } elif move == "aim" {
        self.count = 1 if self.phase() == 1 else 2;
        self.enter(stage, "aim", 0.75 * swift);
        stage.tone(90.0, 140.0, 0.6, "sawtooth", 0.08);
    } elif move == "volley" {
        self.count = 2 + self.phase();
        self.enter(stage, "volley", 0.6);
    } else {
        self.count = 4 + 2 * self.phase();
        self.enter(stage, "roar", 0.7);
        stage.tone(70.0, 180.0, 0.9, "sawtooth", 0.1);
    }
}

impl Boss.step(stage: Stage, hero: Hero, orbs: Orbs) {
    if self.id == "" or self.beaten {
        return;
    }
    (hx, _, hz) = hero.run.at;
    (dx, dz) = (hx - self.at[0], hz - self.at[2]);
    near = math.hypot(dx, dz);
    if self.mood == "asleep" {
        if near < 17.0
            and abs(hero.run.at[1] - self.place[1]) < 5.0
            and not hero.busy()
        {
            self.enter(stage, "roar", 1.6);
            self.count = 0;
            stage.tone(60.0, 200.0, 1.4, "sawtooth", 0.14);
        }
        return;
    }
    if hero.down > 0.0 {
        return;
    }
    self.left -= STEP;
    was = self.flash;
    self.flash = max(0.0, self.flash - STEP);
    if self.mood in ["rest", "draw", "aim", "volley", "roar"] {
        long = max(0.1, near);
        self.aim = (dx / long, dz / long);
        self.yaw = math.degrees(math.atan2(dx, dz));
    }
    self.act(stage, hero, orbs);
    if self.beaten {
        return;
    }
    stage.place(self.id, self.at, (self.yaw, 0.0, 0.0));
    self.watch(stage, hero);
    if self.flash > 0.0 {
        stage.paint(self.id, Coat(1.0, 1.0, 1.0, emission=0.25, amount=0.45));
    } elif was > 0.0 {
        stage.paint(self.id, None);
    }
    (dx, dz) = (hx - self.at[0], hz - self.at[2]);
    low = hero.run.at[1] - self.at[1];
    if math.hypot(dx, dz) < 2.7
        and -1.0 < low < 3.6
        and self.mood not in ["stun", "end", "roar"]
    {
        hero.hurt(stage, self.at, 2 if self.mood in ["charge", "leap"] else 1);
    }
}

impl Boss.watch(stage: Stage, hero: Hero) {
    act = stage.perform(self.id);
    (x, y, z) = hero.run.at;
    goal = 0.0 if self.mood in ["stun", "end", "roar", "leap"] else 1.0;
    self.keen += (goal - self.keen) * 0.12;
    act.gaze = Gaze("head", (x, y + 2.2, z), 0.5, self.keen);
}

impl Boss.act(stage: Stage, hero: Hero, orbs: Orbs) {
    (hx, _, hz) = hero.run.at;
    floor = self.place[1];
    swift = [1.0, 0.8, 0.6][self.phase() - 1];
    done = self.left <= 0.0;
    if self.mood == "rest" {
        rate = 2.2 * STEP;
        self.at = (
            self.at[0] + self.aim[0] * rate,
            floor,
            self.at[2] + self.aim[1] * rate,
        );
        if done {
            self.choose(stage, hero);
        }
    } elif self.mood == "draw" and done {
        self.start = self.at;
        (gx, gz) = (hx - self.place[0], hz - self.place[2]);
        k = min(1.0, (self.arena - 3.0) / max(0.1, math.hypot(gx, gz)));
        self.goal = (self.place[0] + gx * k, floor, self.place[2] + gz * k);
        self.enter(stage, "leap", 0.62);
    } elif self.mood == "leap" {
        k = 1.0 - max(0.0, self.left) / 0.62;
        self.at = (
            self.start[0] + (self.goal[0] - self.start[0]) * k,
            floor + 7.0 * 4.0 * k * (1.0 - k),
            self.start[2] + (self.goal[2] - self.start[2]) * k,
        );
        if done {
            self.at = self.goal;
            hero.shake = 0.4;
            orbs.spread(stage, (self.at[0], floor + 0.3, self.at[2]), 24.0);
            self.count -= 1;
            if self.count > 0 {
                self.enter(stage, "draw", 0.55 * swift);
            } else {
                self.enter(stage, "rest", 1.5 * swift);
                stage.perform(self.id).cue("land");
            }
        }
    } elif self.mood == "aim" and done {
        self.enter(stage, "charge", 1.5);
    } elif self.mood == "charge" {
        rate = 19.0 * STEP;
        self.at = (
            self.at[0] + self.aim[0] * rate,
            floor,
            self.at[2] + self.aim[1] * rate,
        );
        (gx, gz) = (self.at[0] - self.place[0], self.at[2] - self.place[2]);
        out = math.hypot(gx, gz);
        if out > self.arena - 2.5 and gx * self.aim[0] + gz * self.aim[1] > 0.0
            or done
        {
            k = min(1.0, (self.arena - 2.5) / max(0.1, out));
            self.at = (self.place[0] + gx * k, floor, self.place[2] + gz * k);
            hero.shake = 0.3;
            stage.puff(stage.effect("thump"), self.at);
            stage.tone(150.0, 50.0, 0.3, "triangle", 0.2);
            self.count -= 1;
            if self.count > 0 {
                self.enter(stage, "aim", 0.5 * swift);
            } else {
                self.enter(stage, "stun", 2.0);
            }
        }
    } elif self.mood == "volley" and done {
        self.count -= 1;
        top = (self.at[0], floor + 2.4, self.at[2]);
        fan = [-0.5, -0.25, 0.0, 0.25, 0.5]
            if self.count % 2 == 0
            else [-0.36, -0.12, 0.12, 0.36];
        for turn in fan {
            orbs.throw(stage, top, (hx, floor + 0.8, hz), 11.0, turn);
        }
        if self.count > 0 {
            self.enter(stage, "volley", 0.55 * swift);
            stage.perform(self.id).cues = {"throw_a" if self.count % 2 else "throw_b"};
        } else {
            self.enter(stage, "rest", 1.2 * swift);
        }
    } elif self.mood == "roar" and done {
        for k in range(self.count) {
            wide = 0.0 if k == 0 else self.dice.uniform(3.0, 11.0);
            turn = self.dice.uniform(0.0, 6.28);
            (x, z) = (hx + wide * math.sin(turn), hz + wide * math.cos(turn));
            if math.hypot(x - self.place[0], z - self.place[2]) < self.arena {
                orbs.call_down(stage, (x, floor + 0.1, z), 0.9 + 0.08 * k);
            }
        }
        self.enter(stage, "rest", 1.7 * swift);
    } elif self.mood == "stun" and done {
        self.enter(stage, "rest", 0.5);
    } elif self.mood == "end" {
        if int(self.left * 10.0) % 3 == 0 {
            turn = self.left * 9.0;
            burst = (
                self.at[0] + 2.0 * math.sin(turn),
                floor + 2.5,
                self.at[2] + 2.0 * math.cos(turn),
            );
            stage.puff(stage.effect("clash"), burst);
        }
        if done {
            self.beaten = True;
            stage.hide(self.id);
            for up in [1.0, 2.5, 4.0] {
                stage.puff(stage.effect("burst"), (self.at[0], floor + up, self.at[2]));
            }
            stage.sound("victory");
        }
    }
}

impl Boss.struck(stage: Stage, blow: Blow) -> int {
    if not self.awake() or self.mood == "end" {
        return 0;
    }
    level = max(self.at[1], min(self.at[1] + 4.5, blow.at[1]));
    if math.dist((self.at[0], level, self.at[2]), blow.at) > blow.reach + 2.1 {
        return 0;
    }
    old = self.phase();
    self.health = max(0, self.health - blow.power * (2 if self.mood == "stun" else 1));
    self.flash = 0.1;
    if self.mood == "rest" {
        stage.perform(self.id).cue("hit");
    }
    stage.tone(210.0, 90.0, 0.12, "square", 0.07);
    if self.health <= 0 {
        self.enter(stage, "end", 2.2);
    } elif self.phase() != old {
        self.count = 0;
        self.enter(stage, "roar", 1.3);
        stage.tone(60.0, 240.0, 1.2, "sawtooth", 0.14);
    }
    return 1;
}
