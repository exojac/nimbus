glob INK: int = 0x141a33a8,
     GOLD: int = 0xffd668ff,
     PALE: int = 0xffffffff;

def faded(color: int, much: float) -> int {
    return (color & 0xffffff00) | int(max(0.0, min(1.0, much)) * (color & 0xff));
}

impl Screen.draw(panel: Panel, hero: Hero, tale: Tale) {
    if self.shade > 0.0 {
        panel.box(0.0, 0.0, panel.width, panel.height, faded(0x1b2352ff, self.shade));
    }
    self.meters(panel, hero, tale);
    self.way(panel);
    self.news(panel, tale);
}

impl Screen.moon(panel: Panel, x: float, y: float, size: float) {
    last: tuple[float, float, float, float] | None = None;
    for k in range(15) {
        t = k / 14.0;
        turn = 0.75 + t * 4.78;
        thick = size * 0.34 * math.sin(math.pi * (0.03 + 0.94 * t)) ** 0.8;
        (c, s) = (math.cos(turn), math.sin(turn));
        (cx, cy) = (x + c * size * 0.62, y + s * size * 0.62);
        now = (
            cx + c * thick,
            cy + s * thick,
            cx - c * thick * 0.9,
            cy - s * thick * 0.9,
        );
        if last is not None {
            panel.canvas.convex(
                [
                    (last[0], last[1]),
                    (now[0], now[1]),
                    (now[2], now[3]),
                    (last[2], last[3]),
                ],
                GOLD,
            );
        }
        last = now;
    }
}

impl Screen.heart(panel: Panel, x: float, y: float, size: float, color: int) {
    for side in [-1.0, 1.0] {
        ring: list[tuple[float, float]] = [];
        for k in range(17) {
            t = math.pi * k / 16.0;
            wide = 16.0 * math.sin(t) ** 3;
            tall = 13.0 * math.cos(t)
                - 5.0 * math.cos(2.0 * t)
                - 2.0 * math.cos(3.0 * t)
                - math.cos(4.0 * t);
            ring.append((x + side * wide * size / 16.0, y - tall * size / 16.0));
        }
        for k in range(1, 16) {
            (a, b) = (ring[k], ring[k + 1]);
            panel.canvas.triangle(x, y, a[0], a[1], b[0], b[1], color);
        }
    }
}

impl Screen.meters(panel: Panel, hero: Hero, tale: Tale) {
    most = tale.most();
    panel.box(22.0, 20.0, 34.0 * most + 22.0, 62.0, INK, 18.0);
    for k in range(most) {
        x = 50.0 + 34.0 * k;
        full = k < hero.hearts;
        beat = 1.0
            + (
                0.1 * math.sin(tale.clock * 9.0)
                    if full and hero.hearts <= 1
                    else 0.0
            );
        self.heart(panel, x, 43.0, 13.5 * beat, 0xff5470ff if full else 0xffffff26);
        if full {
            panel.canvas.circle(x - 5.5, 38.5, 2.6, 0xffffff90);
        }
    }
    wide = (34.0 * most - 10.0) / LIGHT;
    for k in range(LIGHT) {
        color = 0x8fe9ffff if k < hero.light else 0xffffff24;
        panel.box(38.0 + wide * k, 65.0, wide - 3.0, 6.0, color, 3.0);
    }
    if hero.light >= 3 and hero.hearts < most {
        panel.text("Hold Q to heal", 38.0, 90.0, 17.0, 0xd6f7ffff);
    }
    if hero.swimming {
        (x, y) = (panel.width / 2.0 - 84.0, panel.height * 0.62);
        panel.box(x - 4.0, y - 4.0, 176.0, 17.0, INK, 8.5);
        panel.box(
            x,
            y,
            max(9.0, 168.0 * hero.breath),
            9.0,
            0x8fe9ffff if hero.breath > 0.35 else 0xff5470ff,
            4.5,
        );
    }
    said = f"{tale.moons()}/{self.all_moons}";
    long = panel.measure(said, 27.0)[0];
    right = panel.width - 22.0;
    panel.box(right - long - 72.0, 20.0, long + 72.0, 46.0, INK, 23.0);
    self.moon(panel, right - long - 42.0, 43.0, 13.0);
    panel.text(said, right - 18.0, 30.0, 27.0, PALE, align="right");
}

impl Screen.way(panel: Panel) {
    x = panel.width / 2.0;
    if self.boss > 0.0 {
        wide = min(640.0, panel.width * 0.6);
        base = panel.height - 60.0;
        panel.text("The Thunderhead", x, base - 38.0, 27.0, PALE, align="center");
        panel.box(x - wide / 2.0 - 5.0, base - 5.0, wide + 10.0, 22.0, INK, 11.0);
        panel.box(x - wide / 2.0, base, max(12.0, wide * self.boss), 12.0, GOLD, 6.0);
        panel.box(
            x - wide / 2.0 + 4.0,
            base + 2.0,
            max(4.0, wide * self.boss - 8.0),
            3.0,
            0xffffff70,
            1.5,
        );
        return;
    }
    if self.away > 0.0 {
        said = self.goal;
        far = f"{int(self.away)} m";
        long = panel.measure(said, 18.0)[0];
        more = panel.measure(far, 18.0)[0];
        wide = long + more + 76.0;
        left = x - wide / 2.0;
        panel.box(left, 20.0, wide, 38.0, INK, 19.0);
        turn = self.bearing;
        (s, c) = (math.sin(turn), -math.cos(turn));
        (cx, cy) = (left + 23.0, 39.0);
        for side in [-1.0, 1.0] {
            panel.canvas.convex(
                [
                    (cx + s * 12.0, cy + c * 12.0),
                    (cx - s * 4.0, cy - c * 4.0),
                    (
                        cx - s * 9.0 + c * 8.0 * side,
                        cy - c * 9.0 - s * 8.0 * side,
                    ),
                ],
                GOLD if side > 0.0 else 0xffb93aff,
            );
        }
        panel.text(said, left + 44.0, 30.0, 18.0, PALE);
        panel.text(far, left + wide - 18.0, 30.0, 18.0, GOLD, align="right");
    }
}

impl Screen.news(panel: Panel, tale: Tale) {
    (x, tall) = (panel.width / 2.0, panel.height);
    if tale.shown > 0.0 and self.boss <= 0.0 {
        seen = min(1.0, tale.shown * 1.4);
        if tale.title {
            size = 66.0;
            long = panel.measure(tale.title, size)[0];
            top = tall * 0.2;
            panel.text(
                tale.title, x, top, size, faded(0xfff1c4ff, seen), align="center"
            );
            reach = (long * 0.5 + 40.0) * min(1.0, 0.4 + seen);
            for side in [-1.0, 1.0] {
                panel.canvas.convex(
                    [
                        (x + side * 14.0, top + 80.0),
                        (x + side * reach, top + 81.0),
                        (x + side * 14.0, top + 82.5),
                    ],
                    faded(GOLD, seen),
                );
            }
            panel.canvas.convex(
                [
                    (x, top + 75.0),
                    (x + 6.0, top + 81.0),
                    (x, top + 87.0),
                    (x - 6.0, top + 81.0),
                ],
                faded(GOLD, seen),
            );
        }
        panel.text(
            tale.under, x, tall * 0.2 + 98.0, 25.0, faded(PALE, seen), align="center"
        );
    }
    said = self.talk;
    if said and self.boss <= 0.0 {
        lines = said.split("|");
        wide = max([panel.measure(line, 21.0)[0] for line in lines]) + 64.0;
        high = 30.0 * len(lines) + 30.0;
        top = tall - 44.0 - high;
        panel.box(x - wide / 2.0, top, wide, high, 0x141a33d0, 18.0);
        for (k, line) in enumerate(lines) {
            panel.text(line, x, top + 18.0 + 30.0 * k, 21.0, PALE, align="center");
        }
    } elif self.hint and self.boss <= 0.0 {
        long = panel.measure(self.hint, 18.0)[0] + 44.0;
        panel.box(x - long / 2.0, tall - 66.0, long, 38.0, INK, 19.0);
        panel.text(self.hint, x, tall - 56.0, 18.0, PALE, align="center");
    }
}
