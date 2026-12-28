impl pressed(color: tuple[float, float, float]) -> Surface {
    side = 48;
    (base, normal) = (bytearray(), bytearray());
    def deep(u: float, v: float) -> float {
        heel = math.hypot(u / 0.52, (v + 0.42) / 0.46);
        sole = math.hypot(u / 0.62, (v - 0.26) / 0.62);
        near = min(heel, sole);
        return max(0.0, min(1.0, (1.0 - near) * 2.6));
    }
    for row in range(side) {
        for column in range(side) {
            (u, v) = (
                (column + 0.5) / side * 2.0 - 1.0,
                (row + 0.5) / side * 2.0 - 1.0,
            );
            d = deep(u, v);
            (du, dv) = (deep(u + 0.05, v) - d, deep(u, v + 0.05) - d);
            unit = 1.0 / math.sqrt(1.0 + 9.0 * (du * du + dv * dv));
            base.extend([255, 255, 255, int(235.0 * min(1.0, d * 1.5))]);
            normal.extend([
                int(127.5 + 127.5 * max(-1.0, min(1.0, 3.0 * du * unit))),
                int(127.5 - 127.5 * max(-1.0, min(1.0, 3.0 * dv * unit))),
                int(127.5 + 127.5 * unit),
                255,
            ]);
        }
    }
    return Surface(
        color=color,
        roughness=1.0,
        metal=0.0,
        base=Image(side, side, bytes(base)),
        normal=Image(side, side, bytes(normal)),
    );
}

impl Tracks.begin(stage: Stage) {
    self.snow = pressed((0.42, 0.53, 0.74));
    self.sand = pressed((0.42, 0.28, 0.14));
    matrix = [0.1, 0.0, 0.0, 0.0, 0.0, 0.1, 0.0, -900.0, 0.0, 0.0, 0.1, 0.0];
    for k in range(KEPT) {
        worn = self.snow if k % 2 == 0 else self.sand;
        stage.stamp(f"track-{k}", Stamp(worn, matrix, 0.0));
    }
}

impl Tracks.step(stage: Stage, hero: Hero, land: str) {
    worn = self.snow if land == "frost" else self.sand if land == "dunes" else None;
    if worn is None or not hero.run.grounded or hero.swimming {
        self.was = hero.run.at;
        return;
    }
    self.far += math.dist(hero.run.at, self.was);
    self.was = hero.run.at;
    if self.far < 0.62 {
        return;
    }
    self.far = 0.0;
    self.print(stage, hero, worn);
}

impl Tracks.print(stage: Stage, hero: Hero, worn: Surface) {
    (x, y, z) = hero.run.at;
    turn = math.radians(hero.run.facing);
    (s, c) = (math.sin(turn), math.cos(turn));
    side = 0.13 if self.count % 2 == 0 else -0.13;
    (long, wide, deep) = (0.24, 0.15, 0.35);
    matrix = [
        wide * c,
        0.0,
        long * s,
        x + side * c,
        0.0,
        deep,
        0.0,
        y,
        -wide * s,
        0.0,
        long * c,
        z - side * s,
    ];
    stage.stamp(f"track-{self.count % KEPT}", Stamp(worn, matrix, 0.8));
    self.count += 1;
}
