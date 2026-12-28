glob SHINES: dict[str, Shine] = {
         "moon": Shine((14.0, 10.0, 2.6), 9.0, 0.0),
         "piece": Shine((7.0, 5.4, 1.6), 6.0, 0.0),
         "glim": Shine((0.5, 1.9, 2.6), 4.0, 0.0),
         "heart": Shine((12.0, 1.6, 2.6), 9.0, 0.4),
         "gift_dash": Shine((2.4, 5.0, 5.6), 11.0, 0.6),
         "gift_claws": Shine((14.0, 4.0, 1.2), 12.0, 0.6),
         "gift_wings": Shine((8.0, 11.0, 14.0), 12.0, 0.6),
         "crystal": Shine((3.0, 16.0, 26.0), 13.0, 1.8),
         "prison": Shine((5.0, 14.0, 22.0), 12.0, 1.6),
         "shroom": Shine((26.0, 9.0, 44.0), 22.0, 5.6),
         "shroomlet": Shine((1.0, 6.0, 5.4), 6.0, 0.8),
         "rune": Shine((1.4, 9.0, 8.2), 8.0, 1.9, 1.1),
         "post_g": Shine((2.0, 9.0, 8.0), 9.0, 2.4),
         "post_f": Shine((18.0, 10.0, 3.6), 10.0, 2.4),
         "brazier": Shine((70.0, 30.0, 8.0), 15.0, 2.6, 0.0, 0.0, True),
         "lantern": Shine((30.0, 15.0, 4.0), 12.0, 2.4, 1.2, 0.0, True),
         "cabin": Shine((60.0, 34.0, 10.0), 14.0, 2.0, 1.2, 3.4, True),
         "bench": Shine((22.0, 13.0, 4.6), 13.0, 2.05, 1.15, -0.2, True),
     },
     BOLT: Shine = Shine((3.4, 2.7, 1.5), 9.0, 0.75, 0.55, 0.8);

impl Shine.lamp(
    at: tuple[float, float, float], yaw: float = 0.0, much: float = 1.0
) -> Lamp {
    turn = math.radians(yaw);
    (s, c) = (math.sin(turn), math.cos(turn));
    return Lamp(
        at[0] + self.side * c + self.back * s,
        at[1] + self.up,
        at[2] - self.side * s + self.back * c,
        self.reach,
        self.color[0] * much,
        self.color[1] * much,
        self.color[2] * much,
        radius=0.25,
        shadow=self.shadow,
    );
}

impl Glow.arrive(stage: Stage, actors: list[Actor]) {
    for actor in actors {
        shine = SHINES.get(actor.mesh);
        if shine is not None and "Light" not in actor.parts {
            stage.light(actor.id, shine.lamp(actor.at, actor.turn[0]));
        }
    }
}

impl Glow.step(stage: Stage, hero: Hero, mood: Mood) {
    self.clock += STEP;
    (x, y, z) = hero.run.at;
    if int(self.clock * 60.0) % 8 == 0 {
        roof = stage.world().ray((x, y + 1.6, z), (0.0, 45.0, 0.0), 1);
        self.roofed = roof is not None;
    }
    self.shelter += ((1.0 if self.roofed else 0.0) - self.shelter) * 0.03;
    self.bolt(stage, hero, mood);
    self.rim(stage, hero, mood);
    self.storm(stage, hero, mood);
}

impl Glow.bolt(stage: Stage, hero: Hero, mood: Mood) {
    lit = 0.12 + 0.88 * max(mood.lamp, self.shelter);
    if hero.swung > 0.0 or hero.dashing > 0.0 {
        lit += 1.2;
    }
    if hero.healing > 0.0 {
        lit += 2.0 * hero.healing;
    }
    stage.light("hero", BOLT.lamp(hero.run.at, hero.run.facing, lit));
}

impl Glow.rim(stage: Stage, hero: Hero, mood: Mood) {
    (x, y, z) = hero.run.at;
    turn = hero.camera.yaw + 0.5;
    much = 0.55 + 0.45 * max(mood.lamp, self.shelter);
    stage.light(
        "rim",
        Lamp(
            x + 1.15 * math.sin(turn),
            y + 1.95,
            z + 1.15 * math.cos(turn),
            2.7,
            9.0 * much,
            10.5 * much,
            14.0 * much,
            radius=0.3,
        ),
    );
    hero.hit = max(0.0, hero.hit - STEP);
    if hero.hit <= 0.0 {
        stage.light("hit", None);
        return;
    }
    power = 260.0 * hero.hit / 0.09;
    stage.light(
        "hit", Lamp(*hero.hit_at, 9.0, power, power * 0.86, power * 0.55, radius=0.3)
    );
}

impl Glow.storm(stage: Stage, hero: Hero, mood: Mood) {
    self.flash = max(0.0, self.flash - STEP * 2.6);
    self.next -= STEP;
    if mood.storm > 0.5 and self.next <= 0.0 {
        turn = self.clock * 2.399;
        self.next = 2.5 + 3.5 * abs(math.sin(self.clock * 7.7));
        self.flash = 1.0;
        self.where = (math.sin(turn) * 46.0, math.cos(turn) * 46.0);
        stage.tone(58.0, 34.0, 1.6, "sawtooth", 0.05);
    }
    beat = self.flash * (0.6 + 0.4 * math.sin(self.flash * 40.0)) * mood.storm;
    if beat <= 0.01 {
        stage.light("lightning", None);
        return;
    }
    (x, y, z) = hero.run.at;
    stage.light(
        "lightning",
        Lamp(
            x + self.where[0],
            y + 42.0,
            z + self.where[1],
            170.0,
            5200.0 * beat,
            5600.0 * beat,
            7600.0 * beat,
            radius=2.0,
            shadow=True,
        ),
    );
}
