impl Orbs.throw(
    stage: Stage,
    at: tuple[float, float, float],
    goal: tuple[float, float, float],
    speed: float,
    turn: float = 0.0,
) {
    self.made += 1;
    (dx, dy, dz) = (goal[0] - at[0], goal[1] - at[1], goal[2] - at[2]);
    long = max(0.1, math.sqrt(dx * dx + dy * dy + dz * dz));
    (c, s) = (math.cos(turn), math.sin(turn));
    (fx, fz) = (dx * c + dz * s, dz * c - dx * s);
    speeds = (fx / long * speed, dy / long * speed, fz / long * speed);
    id = f"orb-{self.made}";
    self.flying.append(Orb(id, at, speeds));
    stage.create(id, "orb", at, (0.0, 0.0, 0.0), (1.0, 1.0, 1.0));
    stage.tone(520.0, 880.0, 0.12, "sine", 0.06);
}

impl Orbs.spread(stage: Stage, at: tuple[float, float, float], most: float) {
    self.made += 1;
    id = f"wave-{self.made}";
    self.waves.append(Wave(id, at, most));
    stage.create(id, "wave", at, (0.0, 0.0, 0.0), (0.2, 1.0, 0.2));
    stage.puff(stage.effect("thump"), at);
    stage.tone(120.0, 40.0, 0.4, "triangle", 0.25);
}

impl Orbs.call_down(stage: Stage, at: tuple[float, float, float], after: float) {
    self.made += 1;
    id = f"bolt-{self.made}";
    self.bolts.append(Bolt(id, at, after));
    stage.create(id, "mark", at, (0.0, 0.0, 0.0), (1.0, 1.0, 1.0));
}

impl Orbs.step(stage: Stage, hero: Hero) {
    (hx, hy, hz) = hero.run.at;
    chest = (hx, hy + 0.7, hz);
    for orb in list(self.flying) {
        orb.left -= STEP;
        (x, y, z) = orb.at;
        (vx, vy, vz) = orb.speed;
        orb.at = (x + vx * STEP, y + vy * STEP, z + vz * STEP);
        spin = orb.left * 400.0;
        stage.place(orb.id, orb.at, (spin, spin * 0.6, 0.0));
        if int(orb.left * 60.0) % 3 == 0 {
            stage.puff(stage.effect("trail"), orb.at);
        }
        stage.light(orb.id, Lamp(*orb.at, 8.0, 5.0, 1.4, 3.4, radius=0.4));
        if math.dist(orb.at, chest) < 0.85 {
            hero.hurt(stage, orb.at);
            orb.left = 0.0;
        }
        if orb.left <= 0.0 {
            stage.puff(stage.effect("clash"), orb.at);
            stage.destroy(orb.id);
            self.flying.remove(orb);
        }
    }
    for wave in list(self.waves) {
        wave.size += STEP * 13.0;
        k = wave.size / 5.0;
        stage.place(wave.id, wave.at, (wave.size * 9.0, 0.0, 0.0), (k, 1.0, k));
        (x, y, z) = wave.at;
        for n in range(5) {
            turn = wave.size * 2.399 + n * 1.2566;
            spot = (
                x + wave.size * math.cos(turn),
                y + 0.1,
                z + wave.size * math.sin(turn),
            );
            stage.puff(stage.effect("arc"), spot);
        }
        stage.light(
            wave.id,
            Lamp(
                x,
                y + 3.0,
                z,
                wave.size + 9.0,
                14.0 + 1.6 * wave.size,
                10.0 + 1.1 * wave.size,
                4.0,
                radius=1.0,
            ),
        );
        off = math.hypot(hx - wave.at[0], hz - wave.at[2]);
        if abs(off - wave.size) < 0.7 and hy - wave.at[1] < 0.9 {
            hero.hurt(stage, wave.at);
        }
        if wave.size > wave.most {
            stage.destroy(wave.id);
            self.waves.remove(wave);
        }
    }
    for bolt in list(self.bolts) {
        bolt.left -= STEP;
        if not bolt.fallen and bolt.left <= 0.0 {
            (bolt.fallen, bolt.left) = (True, 0.22);
            stage.destroy(bolt.id);
            stage.create(bolt.id, "ray", bolt.at, (0.0, 0.0, 0.0), (1.0, 1.0, 1.0));
            stage.puff(stage.effect("thump"), bolt.at);
            stage.light(
                bolt.id,
                Lamp(
                    bolt.at[0],
                    bolt.at[1] + 5.0,
                    bolt.at[2],
                    46.0,
                    240.0,
                    225.0,
                    160.0,
                    radius=0.6,
                    shadow=True,
                ),
            );
            stage.tone(900.0, 60.0, 0.25, "sawtooth", 0.08);
            if math.hypot(hx - bolt.at[0], hz - bolt.at[2]) < 2.0 {
                hero.hurt(stage, bolt.at);
            }
        } elif bolt.fallen and bolt.left <= 0.0 {
            stage.destroy(bolt.id);
            self.bolts.remove(bolt);
        }
    }
}

impl Orbs.struck(stage: Stage, blow: Blow) -> int {
    count = 0;
    for orb in self.flying {
        if math.dist(orb.at, blow.at) < blow.reach + 0.3 {
            orb.left = 0.0;
            count += 1;
        }
    }
    return count;
}

impl Orbs.clear(stage: Stage) {
    for id in [one.id for one in self.flying]
        + [one.id for one in self.waves]
        + [one.id for one in self.bolts] {
        stage.destroy(id);
    }
    (self.flying, self.waves, self.bolts) = ([], [], []);
}
