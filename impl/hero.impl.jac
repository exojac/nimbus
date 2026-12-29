impl Hero.busy -> bool {
    return self.down > 0.0 or self.resting or self.cheer > 0.0;
}

impl Hero.step(stage: Stage, pad: Pad, tale: Tale) {
    run = self.run;
    self.blow = None;
    self.safe = max(0.0, self.safe - STEP);
    self.cooled = max(0.0, self.cooled - STEP);
    self.dashed = max(0.0, self.dashed - STEP);
    if self.dashing > 0.0 {
        self.dashing = max(0.0, self.dashing - STEP);
        if self.dashing <= 0.0 {
            (x, y, z) = run.velocity;
            k = min(1.0, 9.5 / max(0.1, math.hypot(x, z)));
            run.velocity = (x * k, y, z * k);
        }
    }
    self.shake = max(0.0, self.shake - STEP);
    self.shaken += STEP;
    self.camera.look(pad.look_x * 0.012, pad.look_y * 0.01);
    self.camera.idle = math.hypot(pad.move_x, pad.move_y) < 0.1;
    if self.busy() {
        self.cheer = max(0.0, self.cheer - STEP);
        run.run((0.0, 0.0), STEP, False, False);
        self.show(stage);
        return;
    }
    if run.grounded {
        self.stood += STEP;
        (self.spare, self.wing) = (True, True);
        if self.stood > 0.24 {
            self.chain = 0;
        }
        if self.stood > 0.3 and stage.wet(run.at) <= 0.0 and run.pace() > 1.0 {
            if not self.solid or math.dist(self.solid[-1], run.at) > 1.6 {
                self.solid = self.solid[-2:] + [run.at];
            }
        }
    }
    self.dash(stage, pad, tale);
    self.slam(stage, pad);
    self.strike(stage, pad);
    self.heal(stage, pad, tale);
    self.swim(stage, pad);
    self.jumps(stage, pad, tale);
    self.show(stage);
    if run.at[1] < -9.0 {
        self.slip(stage);
    }
}

impl Hero.jumps(stage: Stage, pad: Pad, tale: Tale) {
    run = self.run;
    run.jump = JUMPS[self.chain];
    run.speed = 2.0 if self.healing > 0.0 else 4.6 if self.swimming else 8.2;
    leaps = pad.pressed("jump");
    if leaps and not run.grounded and run.air > run.late and not self.swimming {
        if run.wall is not None and "claws" in tale.skills {
            (x, _, z) = run.wall;
            run.leap(2.9);
            run.push((x * 7.0, run.velocity[1], z * 7.0), 0.11);
            (self.spare, self.wing) = (True, True);
            stage.puff(stage.effect("dust"), run.at);
            stage.tone(360.0, 640.0, 0.12, "triangle");
            leaps = False;
        } elif self.wing and self.slamming <= 0.0 and "wings" in tale.skills {
            run.leap(3.8);
            self.wing = False;
            stage.perform("hero").cue("flip");
            stage.puff(stage.effect("feather"), run.at);
            stage.tone(420.0, 840.0, 0.16, "triangle");
            leaps = False;
        }
    }
    if run.wall is not None and "claws" in tale.skills and run.velocity[1] < -2.4 {
        run.velocity = (run.velocity[0], -2.4, run.velocity[2]);
    }
    wish = self.camera.ahead(pad.move_x, pad.move_y);
    stood = run.grounded;
    (vx, _, vz) = run.velocity;
    if stood and wish[0] * vx + wish[1] * vz < -3.5 {
        stage.perform("hero").cue("skid");
        stage.puff(stage.effect("dust"), run.at);
    }
    run.run(wish, STEP, leaps, pad.held("jump"));
    if stood
        and not run.grounded
        and not run.leapt
        and self.dashing <= 0.0
        and self.safe < 1.0
    {
        run.velocity = (wish[0] * run.speed, run.velocity[1], wish[1] * run.speed);
    }
    if run.leapt {
        if self.chain == 2 {
            stage.perform("hero").cue("flip");
            stage.puff(stage.effect("feather"), run.at);
        }
        stage.tone(
            300.0 + 70.0 * self.chain, 560.0 + 130.0 * self.chain, 0.13, "triangle"
        );
        self.chain = (self.chain + 1) % 3 if run.pace() > 3.0 else 0;
        self.stood = 0.0;
        self.springing += 3.4;
        stage.puff(stage.effect("step"), run.at);
    }
    if run.landed {
        self.stood = 0.0;
        if self.fell > 5.0 {
            stage.perform("hero").cue("land");
        }
        self.springing -= min(6.5, 1.4 + self.fell * 0.24);
        self.press = max(self.press, min(1.0, self.fell * 0.07));
        if self.fell > 15.0 {
            self.shake = max(self.shake, 0.08);
        }
        stage.puff(stage.effect("dust"), run.at);
        stage.tone(120.0, 60.0, 0.07, "triangle", 0.06);
    }
    self.fell = max(0.0, -run.velocity[1]);
}

impl Hero.dash(stage: Stage, pad: Pad, tale: Tale) {
    if not pad.pressed("dash") or "dash" not in tale.skills or self.swimming {
        return;
    }
    if self.dashed > 0.0 or not self.spare or self.slamming > 0.0 {
        return;
    }
    run = self.run;
    (x, z) = self.camera.ahead(pad.move_x, pad.move_y);
    long = math.hypot(x, z);
    if long < 0.2 {
        turn = math.radians(run.facing);
        (x, z, long) = (math.sin(turn), math.cos(turn), 1.0);
    }
    run.push((x / long * 25.0, 0.0, z / long * 25.0), 0.2);
    self.spare = run.grounded;
    (self.dashed, self.dashing) = (0.45, 0.2);
    stage.perform("hero").cue("dash");
    stage.puff(stage.effect("gust"), (run.at[0], run.at[1] + 0.6, run.at[2]));
    stage.tone(620.0, 200.0, 0.18, "sawtooth", 0.05);
}

impl Hero.slam(stage: Stage, pad: Pad) {
    run = self.run;
    if self.slamming > 0.0 {
        self.slamming += STEP;
        run.velocity = (0.0, 0.5 if self.slamming < 0.2 else -30.0, 0.0);
        if run.grounded and self.slamming > 0.2 or self.swimming {
            if not self.swimming {
                self.blow = Blow(run.at, 3.2, 2);
                self.shake = 0.25;
                self.press = 2.6;
                self.springing -= 7.0;
                stage.puff(stage.effect("thump"), run.at);
                stage.tone(140.0, 45.0, 0.3, "triangle", 0.2);
            }
            self.slamming = 0.0;
        }
        return;
    }
    if pad.pressed("slam")
        and not run.grounded
        and run.air > 0.08
        and not self.swimming
    {
        self.slamming = STEP;
        stage.perform("hero").cue("slam");
        stage.tone(300.0, 700.0, 0.14, "triangle");
    }
}

impl Hero.swim(stage: Stage, pad: Pad) {
    run = self.run;
    deep = stage.wet(run.at);
    was = self.swimming;
    self.swimming = deep > 0.8 or was and deep > 0.45 and not run.grounded;
    if not self.swimming {
        if run.grounded {
            self.breath = min(1.0, self.breath + STEP * 1.5);
        }
        return;
    }
    if not was {
        stage.puff(stage.effect("splash"), (run.at[0], run.at[1] + deep, run.at[2]));
        stage.tone(520.0, 160.0, 0.25, "sine", 0.12);
    }
    (self.spare, self.wing, self.chain) = (True, True, 0);
    (x, y, z) = run.velocity;
    run.velocity = (x, max(-3.0, min(4.0, (deep - 0.8) * 5.0)) + 0.75, z);
    if pad.pressed("jump") {
        run.leap(2.6);
        self.swimming = False;
        stage.puff(stage.effect("splash"), (run.at[0], run.at[1] + deep, run.at[2]));
        stage.tone(300.0, 640.0, 0.14, "sine", 0.1);
    }
    self.breath -= STEP / 8.0;
    if self.breath <= 0.0 {
        self.breath = 1.0;
        self.slip(stage);
    }
}

impl Hero.strike(stage: Stage, pad: Pad) {
    run = self.run;
    if self.swung > 0.0 {
        self.swung -= STEP;
        if self.swung <= 0.0 {
            stage.destroy("slash");
        }
    }
    if not pad.pressed("strike") or self.cooled > 0.0 or self.slamming > 0.0 {
        return;
    }
    self.cooled = 0.3;
    turn = math.radians(run.facing);
    (x, y, z) = run.at;
    low = not run.grounded and run.velocity[1] < 1.0;
    under: list[str] = [];
    if low {
        for part in ["Foe", "Crystal", "Bell", "Tyrant"] {
            under += [actor.id for actor in stage.near((x, y - 0.9, z), 1.5, part)];
        }
    }
    if under {
        self.blow = Blow((x, y - 0.9, z), 1.7, 1, True);
        stage.perform("hero").cue("plunge");
    } else {
        self.side = not self.side;
        self.blow = Blow(
            (x + math.sin(turn) * 1.3, y + 0.6, z + math.cos(turn) * 1.3), 1.75
        );
        stage.perform("hero").cue("strike" if self.side else "backhand");
        if run.grounded {
            run.push((math.sin(turn) * 7.0, 0.0, math.cos(turn) * 7.0), 0.07);
        }
    }
    if self.swung > 0.0 {
        stage.destroy("slash");
    }
    self.swung = 0.11;
    tilt = 14.0 if self.side else -14.0;
    stage.create(
        "slash",
        "slash",
        (x, y + (0.1 if under else 0.65), z),
        (run.facing, 80.0 if under else 0.0, tilt),
        (1.0, 1.0, 1.0),
    );
    stage.tone(900.0 if self.side else 760.0, 260.0, 0.09, "triangle", 0.07);
}

impl Hero.connect(stage: Stage, count: int) {
    blow = self.blow;
    if count <= 0 or blow is None {
        return;
    }
    self.light = min(LIGHT, self.light + 1);
    self.shake = max(self.shake, 0.1);
    stage.puff(stage.effect("clash"), blow.at);
    stage.puff(stage.effect("smite"), blow.at);
    self.hit = 0.09;
    self.hit_at = blow.at;
    stage.tone(1250.0, 700.0, 0.07, "square", 0.05);
    if blow.down {
        self.bounce(stage, 2.6);
    }
}

impl Hero.bounce(stage: Stage, rise: float) {
    self.run.leap(rise);
    (self.spare, self.wing, self.slamming) = (True, True, 0.0);
    if rise > 5.0 {
        stage.perform("hero").cue("flip");
    }
}

impl Hero.heal(stage: Stage, pad: Pad, tale: Tale) {
    able = self.light >= 3 and self.hearts < tale.most() and self.run.grounded;
    if not able or not pad.held("heal") {
        self.healing = 0.0;
        return;
    }
    if self.healing <= 0.0 {
        stage.tone(330.0, 660.0, 0.8, "sine", 0.08);
    }
    self.healing += STEP;
    if self.healing >= 0.8 {
        self.healing = 0.0;
        self.light -= 3;
        self.hearts += 1;
        stage.puff(
            stage.effect("spark"),
            (self.run.at[0], self.run.at[1] + 0.8, self.run.at[2]),
        );
        stage.tone(660.0, 990.0, 0.3, "sine", 0.12);
    }
}

impl Hero.hurt(stage: Stage, source: tuple[float, float, float], power: int = 1) {
    if self.safe > 0.0 or self.busy() {
        return;
    }
    run = self.run;
    self.hearts = max(0, self.hearts - power);
    (self.safe, self.healing, self.slamming, self.shake) = (1.3, 0.0, 0.0, 0.3);
    (dx, dz) = (run.at[0] - source[0], run.at[2] - source[2]);
    long = max(0.1, math.hypot(dx, dz));
    run.push((dx / long * 9.0, 6.5, dz / long * 9.0), 0.1);
    stage.perform("hero").cue("ouch");
    stage.puff(stage.effect("clash"), (run.at[0], run.at[1] + 0.7, run.at[2]));
    stage.tone(320.0, 80.0, 0.3, "sawtooth", 0.09);
    if self.hearts <= 0 {
        self.down = 1.6;
        stage.sound("fallen");
    }
}

impl Hero.slip(stage: Stage) {
    self.hearts -= 1;
    (self.safe, self.slamming, self.swimming) = (1.5, 0.0, False);
    stage.tone(400.0, 90.0, 0.4, "sine", 0.12);
    if self.hearts <= 0 {
        self.down = 1.6;
        stage.sound("fallen");
    }
    if self.solid {
        self.settle(self.solid[0], math.radians(self.run.facing));
    }
}

impl Hero.settle(at: tuple[float, float, float], yaw: float) {
    self.run.place(at);
    self.camera.place(at, yaw);
}

impl Hero.show(stage: Stage) {
    run = self.run;
    self.move_like_life(stage);
    (wide, tall) = (1.0 - self.spring * 0.45, 1.0 + self.spring);
    self.emote(stage);
    stage.place(
        "hero",
        run.at,
        (self.faces, min(9.0, run.pace() * 0.9) if run.grounded else 0.0, self.tilt),
        (wide, tall, wide),
    );
    act = stage.perform("hero");
    act.values["speed"] = run.pace();
    act.values["rise"] = run.velocity[1];
    act.values["air"] = 0.0 if run.grounded else 1.0;
    act.values["dashing"] = 1.0 if self.dashing > 0.0 else 0.0;
    act.values["swimming"] = 1.0 if self.swimming else 0.0;
    act.values["sitting"] = 1.0 if self.resting else 0.0;
    act.values["cheering"] = 1.0 if self.cheer > 0.0 else 0.0;
    act.values["clinging"] = 1.0 if self.clings() else 0.0;
    if self.swung > 0.0 {
        stage.place(
            "slash",
            (run.at[0], run.at[1] + 0.65, run.at[2]),
            (run.facing, 0.0, 14.0 if self.side else -14.0),
        );
    }
    if self.safe > 0.0 and self.down <= 0.0 and int(self.safe * 12.0) % 2 == 1 {
        stage.paint("hero", Coat(1.0, 1.0, 1.0, emission=0.5, amount=0.6));
    } elif self.healing > 0.0 {
        stage.paint("hero", Coat(0.5, 0.95, 1.0, emission=0.8, amount=0.5));
    } else {
        stage.paint("hero", None);
    }
}

impl Hero.move_like_life(stage: Stage) {
    run = self.run;
    self.springing -= (self.spring * 420.0 + self.springing * 20.0) * STEP;
    self.spring = max(-0.32, min(0.3, self.spring + self.springing * STEP));
    self.press += (0.0 - self.press) * 0.09;
    turned = (run.facing - self.faced + 180.0) % 360.0 - 180.0;
    self.faced = run.facing;
    pace = run.pace();
    lean = max(-15.0, min(15.0, turned * pace * 0.32)) if not self.swimming else 0.0;
    self.tilt += (lean - self.tilt) * 0.16;
    rush = 1.0 if self.dashing > 0.0 else max(0.0, min(1.0, pace / 8.2)) * 0.3;
    self.wide += (rush - self.wide) * (0.3 if rush > self.wide else 0.07);
    if run.grounded and pace > 3.0 {
        self.strode += pace * STEP;
        if self.strode > 1.9 {
            self.strode = 0.0;
            stage.puff(stage.effect("step"), run.at);
            stage.tone(150.0, 90.0, 0.045, "triangle", 0.022);
        }
    } else {
        self.strode = 1.2;
    }
}

impl Hero.clings -> bool {
    run = self.run;
    return run.wall is not None and run.velocity[1] < 0.0 and not run.grounded;
}

impl Hero.emote(stage: Stage) {
    run = self.run;
    act = stage.perform("hero");
    self.faces = run.facing;
    wall = run.wall;
    if self.clings() and wall is not None {
        self.faces = math.degrees(math.atan2(-wall[0], -wall[2]));
    }
    still = run.grounded and run.pace() < 0.3 and not self.busy();
    self.idled = self.idled + STEP if still else 0.0;
    if self.idled > 6.5 {
        self.idled = -4.0;
        act.cue("stretch");
    }
    if "eyes" not in act.over {
        act.over["eyes"] = Performer(act.rig, act.clips, lone("blink", True));
    }
    act.over["eyes"].share = 1.0 if act.act() in ["go", "rise", "sit", "swim"] else 0.0;
    self.look_about(stage);
}

impl Hero.look_about(stage: Stage) {
    (x, y, z) = self.run.at;
    turn = math.radians(self.faces);
    (goal, best) = (self.seen, 9.0);
    (bx, by_, bz, wide) = self.bulk;
    if wide > 0.0 {
        (goal, best) = ((bx, by_ + 0.6, bz), 0.0);
    } else {
        for part in ["Foe", "Moon", "Gift", "Heart", "Talk", "Piece"] {
            for actor in stage.near((x, y, z), best, part) {
                if actor.id not in stage.now {
                    continue;
                }
                (px, py, pz) = stage.now[actor.id].at;
                far = math.dist((px, py, pz), (x, y, z));
                ahead = (px - x) * math.sin(turn) + (pz - z) * math.cos(turn);
                if 0.6 < far < best and ahead > -0.15 * far {
                    (goal, best) = ((px, py + 0.5, pz), far);
                }
            }
        }
    }
    calm = self.busy() or self.dashing > 0.0 or self.swimming or self.clings();
    want = 0.85 if best < 9.0 and not calm else 0.0;
    self.curious += (want - self.curious) * 0.09;
    if want > 0.0 {
        ease = 0.16 if self.curious > 0.1 else 1.0;
        self.seen = (
            self.seen[0] + (goal[0] - self.seen[0]) * ease,
            self.seen[1] + (goal[1] - self.seen[1]) * ease,
            self.seen[2] + (goal[2] - self.seen[2]) * ease,
        );
    }
    stage.perform("hero").gaze = Gaze("head", self.seen, 0.95, self.curious);
}

impl Hero.follow(stage: Stage) {
    run = self.run;
    self.regard();
    self.camera.follow(stage.world(), run.at, run.facing, run.pace(), STEP);
    clear = self.clearing();
    self.room += (clear - self.room) * (0.4 if clear < self.room else 0.07);
}

impl Hero.regard {
    (camera, run) = (self.camera, self.run);
    (x, y, z, wide) = self.bulk;
    proud = self.cheer > 0.0 and self.down <= 0.0;
    goal = 4.3 if proud else 8.2 if wide > 0.0 else 6.4;
    camera.away += (goal - camera.away) * (1.0 - math.exp(-STEP * 4.5));
    camera.swing = 0.0 if wide > 0.0 else 1.1;
    if proud {
        off = camera.yaw + math.pi - math.radians(run.facing);
        off = math.atan2(math.sin(off), math.cos(off));
        run.facing += math.degrees(off) * (1.0 - math.exp(-STEP * 17.0));
        camera.pitch += (-0.14 - camera.pitch) * (1.0 - math.exp(-STEP * 3.0));
    } elif wide > 0.0 and (camera.rested > 0.7 or self.room < 0.9) {
        off = math.atan2(x - run.at[0], z - run.at[2]) - camera.yaw;
        off = math.atan2(math.sin(off), math.cos(off));
        off += 0.24 if off < 0.0 else -0.24;
        rate = 5.0 if self.room < 0.9 else 1.8;
        camera.yaw += off * (1.0 - math.exp(-STEP * rate));
    }
}

impl Hero.clearing -> float {
    (cx, cy, cz, wide) = self.bulk;
    seen = self.camera.eye();
    (fx, fy, fz) = self.camera.focus;
    (dx, dy, dz) = (seen.x - fx, seen.y - fy, seen.z - fz);
    long = math.hypot(dx, dy, dz);
    if wide <= 0.0 or long < 0.1 {
        return 1.0;
    }
    (dx, dy, dz) = (dx / long, dy / long, dz / long);
    (ox, oy, oz) = (fx - cx, fy - cy, fz - cz);
    along = ox * dx + oy * dy + oz * dz;
    left = along * along - (ox * ox + oy * oy + oz * oz - wide * wide);
    if left <= 0.0 {
        return 1.0;
    }
    enters = -along - math.sqrt(left);
    if enters <= 0.0 or enters >= long {
        return 1.0;
    }
    return max(2.4, enters - 0.3) / long;
}

impl Hero.eye -> Perspective {
    seen = self.camera.eye();
    seen.far = 9000.0;
    if self.room < 0.999 {
        (fx, fy, fz) = self.camera.focus;
        seen.x = fx + (seen.x - fx) * self.room;
        seen.y = fy + (seen.y - fy) * self.room;
        seen.z = fz + (seen.z - fz) * self.room;
        seen.y += 1.5 * (1.0 - self.room);
        seen.pitch -= 0.3 * (1.0 - self.room);
    }
    seen.fov += 0.16 * self.wide;
    if self.shake > 0.0 {
        seen.y += math.sin(self.shaken * 90.0) * self.shake * 0.3;
        seen.x += math.cos(self.shaken * 73.0) * self.shake * 0.2;
    }
    return seen;
}
