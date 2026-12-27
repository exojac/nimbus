def faded(color: int, much: float) -> int {
    return (color & 0xffffff00) | int(max(0.0, min(1.0, much)) * (color & 0xff));
}

def shadowed(
    panel: Panel, said: str, x: float, y: float, size: float, color: int, align: str
) {
    panel.text(
        said,
        x + size * 0.05,
        y + size * 0.07,
        size,
        faded(0x1a2350c0, (color & 0xff) / 255.0),
        align=align,
    );
    panel.text(said, x, y, size, color, align=align);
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
    for k in range(9) {
        turn = 1.05 + k * 0.52;
        thick = size * (0.16 + 0.26 * math.sin(k / 8.0 * 3.1416));
        panel.canvas.circle(
            x + math.cos(turn) * size * 0.62,
            y + math.sin(turn) * size * 0.62,
            thick,
            0xffd23fff,
        );
    }
}

impl Screen.meters(panel: Panel, hero: Hero, tale: Tale) {
    for k in range(tale.most()) {
        x = 46.0 + 38.0 * k;
        color = 0xff4f6dff if k < hero.hearts else 0x1a235070;
        for (off, tint) in [(2.0, 0x1a235080), (0.0, color)] {
            panel.canvas.circle(x - 7.0, 36.0 + off, 9.0, tint);
            panel.canvas.circle(x + 7.0, 36.0 + off, 9.0, tint);
            panel.canvas.triangle(
                x - 15.0, 40.0 + off, x, 57.0 + off, x + 15.0, 40.0 + off, tint
            );
        }
    }
    for k in range(LIGHT) {
        color = 0x8fe9ffff if k < hero.light else 0x1a235060;
        panel.box(32.0 + 21.0 * k + 5.0 * (k // 3), 68.0, 18.0, 8.0, color);
    }
    if hero.light >= 3 and hero.hearts < tale.most() {
        shadowed(panel, "Hold Q to heal", 32.0, 84.0, 17.0, 0xd6f7ffff, "left");
    }
    if hero.swimming {
        panel.box(
            panel.width / 2.0 - 80.0, panel.height * 0.62, 160.0, 9.0, 0x1a235080
        );
        panel.box(
            panel.width / 2.0 - 80.0,
            panel.height * 0.62,
            160.0 * hero.breath,
            9.0,
            0x8fe9ffff if hero.breath > 0.35 else 0xff4f6dff,
        );
    }
    self.moon(panel, panel.width - 42.0, 42.0, 18.0);
    shadowed(
        panel,
        f"{tale.moons()}/{self.all_moons}",
        panel.width - 72.0,
        24.0,
        34.0,
        0xffffffff,
        "right",
    );
}

impl Screen.way(panel: Panel) {
    (x, y) = (panel.width / 2.0, 30.0);
    if self.boss > 0.0 {
        wide = min(620.0, panel.width * 0.6);
        base = panel.height - 62.0;
        shadowed(panel, "The Thunderhead", x, base - 34.0, 25.0, 0xffffffff, "center");
        panel.box(x - wide / 2.0 - 3.0, base - 3.0, wide + 6.0, 18.0, 0x1a2350c0);
        panel.box(x - wide / 2.0, base, wide * self.boss, 12.0, 0xffcf3fff);
        return;
    }
    if self.away > 0.0 {
        turn = self.bearing;
        (s, c) = (math.sin(turn), -math.cos(turn));
        panel.canvas.circle(x, y + 4.0, 19.0, 0x1a235090);
        panel.canvas.triangle(
            x + s * 15.0,
            y + 4.0 + c * 15.0,
            x + c * 8.0 - s * 7.0,
            y + 4.0 - s * 8.0 - c * 7.0,
            x - c * 8.0 - s * 7.0,
            y + 4.0 + s * 8.0 - c * 7.0,
            0xffd23fff,
        );
        said = f"{self.goal}  ({int(self.away)} m)";
        shadowed(panel, said, x, y + 28.0, 19.0, 0xffffffff, "center");
    }
}

impl Screen.news(panel: Panel, tale: Tale) {
    (x, tall) = (panel.width / 2.0, panel.height);
    if tale.shown > 0.0 {
        seen = min(1.0, tale.shown * 2.0);
        if tale.title {
            shadowed(
                panel,
                tale.title,
                x,
                tall * 0.2,
                62.0,
                faded(0xffe27aff, seen),
                "center",
            );
        }
        shadowed(
            panel,
            tale.under,
            x,
            tall * 0.2 + 72.0,
            27.0,
            faded(0xffffffff, seen),
            "center",
        );
    }
    said = self.talk;
    if said and self.boss <= 0.0 {
        lines = said.split("|");
        wide = max([panel.measure(line, 22.0)[0] for line in lines]) + 56.0;
        top = tall - 74.0 - 30.0 * len(lines);
        panel.box(x - wide / 2.0, top, wide, 30.0 * len(lines) + 28.0, 0x1a2350d0);
        panel.box(x - wide / 2.0, top, 6.0, 30.0 * len(lines) + 28.0, 0xffd23fff);
        for (k, line) in enumerate(lines) {
            panel.text(
                line, x, top + 14.0 + 30.0 * k, 22.0, 0xffffffff, align="center"
            );
        }
    } elif self.hint and self.boss <= 0.0 {
        shadowed(panel, self.hint, x, tall - 54.0, 19.0, 0xffffffff, "center");
    }
}
