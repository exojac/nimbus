impl Tale.load(stage: Stage) {
    kept = stage.saved;
    self.found = {str(one) for one in kept.get("found", [])};
    self.skills = {str(one) for one in kept.get("skills", [])};
    self.lands = {str(one) for one in kept.get("lands", [])};
    self.benches = {
        str(id): [float(v) for v in at]
        for (id, at) in kept.get("benches", {}).items()
    };
    self.home = str(kept.get("home", ""));
    self.opened = bool(kept.get("opened", False));
    self.won = bool(kept.get("won", False));
    self.picture = str(kept.get("picture", "auto"));
    if self.picture not in PICTURES {
        self.picture = "auto";
    }
}

impl Tale.keep(stage: Stage) {
    stage.keep({
        "found": sorted(self.found),
        "skills": sorted(self.skills),
        "lands": sorted(self.lands),
        "benches": self.benches,
        "home": self.home,
        "opened": self.opened,
        "won": self.won,
        "picture": self.picture,
    });
}

impl Tale.tell(title: str, under: str, seconds: float = 3.5, low: bool = False) {
    (self.title, self.under, self.shown) = (title, under, seconds);
    self.low = low;
}

impl Tale.pass_time {
    self.clock += STEP;
    self.shown = max(0.0, self.shown - STEP);
}

impl Tale.moons -> int {
    return len([id for id in self.found if "/moon" in id]);
}

impl Tale.most -> int {
    return HEARTS + len([id for id in self.found if "/heart" in id]);
}
