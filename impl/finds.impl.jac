glob SKILLS: dict[str, tuple[str, str]] = {
    "dash": ("Gale Dash", "Press Shift to dash, on the ground or in the air"),
    "claws": ("Ember Claws", "Slide down walls, and press Space to leap off them"),
    "wings": ("Cloud Wings", "Press Space again in the air for a second jump"),
};

def beside(id: str, name: str) -> str {
    cut = id.rfind("/");
    return id[:cut + 1] + name;
}

impl Finds.arrive(stage: Stage, actors: list[Actor], tale: Tale) {
    for actor in actors {
        parts = actor.parts;
        for part in ["Moon", "Glim", "Heart", "Gift", "Piece"] {
            if part in parts {
                (self.at[actor.id], self.names[actor.id]) = (actor.at, part);
                if actor.id in tale.found {
                    stage.hide(actor.id);
                    self.taken.add(actor.id);
                }
            }
        }
        if "Piece" in parts {
            moon = beside(actor.id, parts["Piece"].of);
            self.pieces[actor.id] = moon;
            self.locks[f"{moon} pieces"] = Lock(moon, "pieces");
            if moon in tale.found {
                stage.hide(actor.id);
                self.taken.add(actor.id);
            }
        }
        if "Crystal" in parts {
            moon = beside(actor.id, parts["Crystal"].holds);
            self.locks[actor.id] = Lock(
                moon, "crystal", actor.id, parts["Crystal"].blows
            );
            if moon in tale.found {
                stage.hide(actor.id);
            }
        }
        if "Bell" in parts {
            bell = parts["Bell"];
            moon = beside(actor.id, bell.holds);
            self.locks[actor.id] = Lock(moon, "bell", actor.id, 0, 0.0, bell.seconds);
        }
        if "Foe" in parts and parts["Foe"].guards {
            moon = beside(actor.id, parts["Foe"].guards);
            self.locks[f"{moon} guards"] = Lock(moon, "guards");
        }
        if "Tyrant" in parts {
            moon = beside(actor.id, parts["Tyrant"].holds);
            self.locks[f"{moon} storm"] = Lock(moon, "storm");
        }
        if "Spring" in parts {
            self.springs[actor.id] = 0.0;
        }
    }
    for lock in self.locks.values() {
        if lock.moon not in tale.found and lock.moon in self.at {
            self.shut.add(lock.moon);
            stage.hide(lock.moon);
        }
    }
}

impl Finds.leave(ids: list[str]) {
    for id in ids {
        self.at.pop(id, None);
        self.names.pop(id, None);
        self.locks.pop(id, None);
        self.locks.pop(f"{id} pieces", None);
        self.locks.pop(f"{id} guards", None);
        self.locks.pop(f"{id} storm", None);
        self.pieces.pop(id, None);
        self.springs.pop(id, None);
        self.taken.discard(id);
        self.shut.discard(id);
        if self.held == id {
            self.held = "";
        }
    }
}

impl Finds.wake(stage: Stage) {
    for id in list(self.taken) {
        if self.names.get(id, "") == "Glim" {
            self.taken.discard(id);
            stage.show(id);
        }
    }
}

impl Finds.step(stage: Stage, hero: Hero, foes: Foes, tale: Tale, pad: Pad) {
    self.locked(stage, foes, tale);
    self.gather(stage, hero, tale);
    self.raise_up(stage, hero, tale);
    self.benches(stage, hero, tale, pad);
    run = hero.run;
    self.talk = "";
    for actor in stage.near(run.at, 7.0, "Talk") {
        if math.dist(actor.at, run.at) < actor.parts["Talk"].reach {
            self.talk = actor.parts["Talk"].said;
        }
    }
    for (id, left) in list(self.springs.items()) {
        spring = stage.actors[id];
        size = spring.size;
        if left > 0.0 {
            self.springs[id] = max(0.0, left - STEP);
            squash = 1.0 - 0.35 * math.sin(left * 9.0) * left / 0.4;
            stage.place(id, spring.at, spring.turn, (1.0, squash, 1.0));
        }
        (x, y, z) = spring.at;
        wide = 1.25 * size[0];
        off = math.hypot(run.at[0] - x, run.at[2] - z);
        rise = run.at[1] - y;
        if off < wide
            and 0.2 < rise < 2.0 * size[1]
            and run.velocity[1] <= 0.5
            and left < 0.2
        {
            hero.bounce(stage, spring.parts["Spring"].rise);
            self.springs[id] = 0.4;
            stage.puff(stage.effect("feather"), run.at);
            stage.tone(200.0, 900.0, 0.25, "sine", 0.14);
        }
    }
}

impl Finds.gather(stage: Stage, hero: Hero, tale: Tale) {
    chest = (hero.run.at[0], hero.run.at[1] + 0.7, hero.run.at[2]);
    for (id, at) in list(self.at.items()) {
        if id in self.taken or id in self.shut {
            continue;
        }
        (x, y, z) = at;
        if abs(x - chest[0]) > 60.0 or abs(z - chest[2]) > 60.0 {
            continue;
        }
        lift = 0.14 * math.sin(tale.clock * 2.4 + x);
        stage.place(id, (x, y + lift, z), (tale.clock * 80.0 + x * 9.0, 0.0, 0.0));
        if math.dist(at, chest) < (1.2 if self.names[id] == "Glim" else 1.6) {
            self.take(stage, hero, tale, id);
        }
    }
}

impl Finds.raise_up(stage: Stage, hero: Hero, tale: Tale) {
    if self.held == "" {
        return;
    }
    if hero.cheer <= 0.0 {
        stage.hide(self.held);
        self.held = "";
        return;
    }
    (x, y, z) = hero.run.at;
    size = 0.62 * min(1.0, hero.cheer * 5.0);
    lift = 2.15 + 0.06 * math.sin(tale.clock * 5.0);
    stage.place(
        self.held, (x, y + lift, z), (tale.clock * 140.0, 0.0, 0.0), (size, size, size)
    );
}

impl Finds.take(stage: Stage, hero: Hero, tale: Tale, id: str) {
    kind = self.names[id];
    at = self.at[id];
    self.taken.add(id);
    stage.hide(id);
    if kind == "Glim" {
        hero.light = min(LIGHT, hero.light + 1);
        stage.puff(stage.effect("twinkle"), at);
        stage.tone(980.0, 1480.0, 0.09, "triangle", 0.06);
        return;
    }
    stage.puff(stage.effect("spark"), at);
    if kind == "Piece" {
        moon = self.pieces[id];
        left = len([
            k
            for (k, of) in self.pieces.items()
            if of == moon and k not in self.taken
        ]);
        stage.tone(700.0 + 90.0 * (5 - left), 0.0, 0.25, "triangle", 0.12);
        tale.tell("", f"{left} moon pieces left" if left else "The moon is whole", 2.0);
        return;
    }
    tale.found.add(id);
    if kind == "Gift" {
        skill = stage.actors[id].parts["Gift"].skill;
        tale.skills.add(skill);
        (title, under) = SKILLS[skill];
        tale.tell(title, under, 7.0, True);
        stage.sound("gift");
        hero.cheer = 1.4;
    } elif kind == "Heart" {
        hero.hearts = tale.most();
        tale.tell("Heart Vessel", "One more heart, for good", 4.0, True);
        stage.sound("gift");
        hero.cheer = 1.0;
    } else {
        tale.tell("Moon found!", stage.actors[id].name, 3.4, True);
        stage.sound("moon");
        if hero.run.grounded {
            hero.cheer = 1.5;
        }
    }
    if hero.cheer > 0.0 {
        self.held = id;
        stage.show(id);
    }
    tale.keep(stage);
}

impl Finds.unlock(stage: Stage, moon: str) {
    if moon in self.shut {
        self.shut.discard(moon);
        stage.show(moon);
        stage.puff(stage.effect("spark"), self.at[moon]);
        stage.sound("reveal");
    }
}

impl Finds.locked(stage: Stage, foes: Foes, tale: Tale) {
    for lock in self.locks.values() {
        if lock.kind == "bell" and lock.left > 0.0 {
            lock.left -= STEP;
            if int(lock.left) != int(lock.left + STEP) {
                stage.tone(
                    880.0 if lock.left < 3.0 else 660.0, 0.0, 0.06, "square", 0.04
                );
            }
            if lock.left <= 0.0 and lock.moon not in self.taken {
                self.shut.add(lock.moon);
                stage.hide(lock.moon);
                stage.tone(400.0, 200.0, 0.3, "triangle", 0.1);
            }
        }
        if lock.moon not in self.shut {
            continue;
        }
        if lock.kind == "guards" and not foes.guarded(lock.moon) {
            self.unlock(stage, lock.moon);
        } elif lock.kind == "storm" and tale.won {
            self.unlock(stage, lock.moon);
        } elif lock.kind == "pieces" {
            left = [
                k
                for (k, of) in self.pieces.items()
                if of == lock.moon and k not in self.taken
            ];
            if not left {
                self.unlock(stage, lock.moon);
            }
        }
    }
}

impl Finds.struck(stage: Stage, blow: Blow) -> int {
    count = 0;
    for (id, lock) in self.locks.items() {
        if lock.id == "" or id not in stage.actors {
            continue;
        }
        at = stage.actors[id].at;
        if math.dist((at[0], at[1] + 0.6, at[2]), blow.at) > blow.reach + 0.9 {
            continue;
        }
        if lock.kind == "crystal" and lock.moon in self.shut {
            lock.blows -= blow.power;
            count += 1;
            stage.puff(stage.effect("shatter"), at);
            stage.tone(1500.0 - 200.0 * lock.blows, 900.0, 0.15, "triangle", 0.1);
            if lock.blows <= 0 {
                stage.hide(id);
                self.unlock(stage, lock.moon);
            }
        } elif lock.kind == "bell"
            and lock.moon not in self.taken
            and lock.left <= 0.0
        {
            lock.left = lock.seconds;
            count += 1;
            stage.tone(1046.0, 0.0, 1.2, "sine", 0.2);
            self.unlock(stage, lock.moon);
        }
    }
    return count;
}

impl Finds.benches(stage: Stage, hero: Hero, tale: Tale, pad: Pad) {
    run = hero.run;
    if hero.resting {
        moved = math.hypot(pad.move_x, pad.move_y) > 0.3 or pad.pressed("jump");
        if moved or pad.pressed("use") {
            hero.resting = False;
        }
        return;
    }
    for actor in stage.near(run.at, 2.6, "Bench") {
        if self.talk == "" {
            self.talk = "Press E to rest and save";
        }
        if pad.pressed("use") and run.grounded {
            turn = math.radians(actor.turn[0]);
            (x, y, z) = actor.at;
            seat = (x + math.sin(turn) * 0.12, y + 0.42, z + math.cos(turn) * 0.12);
            run.place(seat);
            run.facing = actor.turn[0];
            hero.resting = True;
            hero.hearts = tale.most();
            tale.home = actor.id;
            tale.benches[actor.id] = [
                x + math.sin(turn) * 1.2,
                y + 0.3,
                z + math.cos(turn) * 1.2,
                actor.turn[0],
            ];
            stage.puff(stage.effect("spark"), (x, y + 1.0, z));
            stage.sound("rest");
            tale.tell("Rested", "Your journey is saved", 2.5);
            tale.keep(stage);
        }
    }
}
