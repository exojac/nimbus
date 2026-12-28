glob MOODS: dict[str, Mood] = moods(),
     LANDS: list[Land] = [
         Land(
             "vale",
             "Clover Vale",
             "Where the wind learned to sing",
             (0.0, 0.0, 0.0),
             "theme",
             MOODS["vale"],
         ),
         Land(
             "dunes",
             "Amber Dunes",
             "The sun forgot to set",
             (430.0, 0.0, 0.0),
             "dunes",
             MOODS["dunes"],
         ),
         Land(
             "frost",
             "Frostpeak",
             "Where the sky keeps its breath",
             (0.0, 0.0, 430.0),
             "frost",
             MOODS["frost"],
         ),
         Land(
             "gloom",
             "Gloomwood",
             "Lanterns for those who are lost",
             (-430.0, 0.0, 0.0),
             "gloom",
             MOODS["gloom"],
         ),
         Land(
             "crown",
             "Storm Crown",
             "The Thunderhead is waiting",
             (120.0, 120.0, 130.0),
             "crown",
             MOODS["crown"],
         ),
     ];

impl moods -> dict[str, Mood] {
    return {
        "vale": Mood(
            Sun(
                azimuth=3.75,
                elevation=0.72,
                power=5.4,
                red=1.0,
                green=0.93,
                blue=0.8,
                haze=0.0011,
                sky=1.9,
                fill=1.5,
            ),
            Air(
                clouds=0.3,
                thick=0.45,
                base=800.0,
                height=700.0,
                breadth=3400.0,
                wind=(9.0, 4.0),
                mist=0.0006,
                settles=14.0,
            ),
            Look(
                exposure=0.94, saturation=0.96, contrast=1.14, bloom=0.07, vignette=0.1
            ),
        ),
        "dunes": Mood(
            Sun(
                azimuth=3.4,
                elevation=0.3,
                power=6.4,
                red=1.0,
                green=0.79,
                blue=0.55,
                haze=0.0013,
                softness=0.02,
                aerosol_depth=0.06,
                sky=2.2,
                fill=1.25,
            ),
            Air(
                clouds=0.26,
                thick=0.5,
                base=1300.0,
                height=600.0,
                breadth=6200.0,
                wind=(14.0, 0.0),
                mist=0.0011,
                level=3.0,
                settles=18.0,
                tint=(1.04, 1.0, 0.92),
            ),
            Look(
                saturation=1.04, warmth=0.05, contrast=1.14, bloom=0.09, vignette=0.14
            ),
        ),
        "frost": Mood(
            Sun(
                azimuth=3.95,
                elevation=0.36,
                power=4.6,
                red=1.0,
                green=0.9,
                blue=0.78,
                haze=0.0018,
                aerosol_depth=0.02,
                sky=2.0,
                fill=1.35,
            ),
            Air(
                clouds=0.34,
                thick=0.35,
                base=1000.0,
                height=500.0,
                breadth=3000.0,
                wind=(16.0, 9.0),
                mist=0.002,
                level=18.0,
                settles=20.0,
                tint=(0.9, 1.0, 1.12),
            ),
            Look(
                exposure=1.0,
                warmth=-0.03,
                contrast=1.14,
                saturation=1.0,
                bloom=0.09,
                vignette=0.14,
            ),
        ),
        "gloom": Mood(
            Sun(
                azimuth=2.6,
                elevation=0.42,
                power=1.9,
                red=0.55,
                green=0.62,
                blue=1.0,
                haze=0.003,
                softness=0.03,
                sky=1.5,
                fill=1.9,
            ),
            Air(
                clouds=0.24,
                thick=0.5,
                base=900.0,
                height=500.0,
                breadth=3400.0,
                wind=(5.0, 2.0),
                mist=0.009,
                level=4.0,
                settles=9.0,
                tint=(0.6, 0.42, 0.95),
                stars=0.9,
            ),
            Look(exposure=1.6, saturation=1.0, contrast=1.06, bloom=0.12, vignette=0.2),
            lamp=1.0,
        ),
        "crown": Mood(
            Sun(
                azimuth=3.3,
                elevation=0.2,
                power=4.4,
                red=1.0,
                green=0.58,
                blue=0.5,
                haze=0.0018,
                softness=0.03,
                aerosol_depth=0.05,
                sky=0.9,
                fill=1.7,
            ),
            Air(
                clouds=0.74,
                thick=2.4,
                base=420.0,
                height=900.0,
                breadth=2600.0,
                wind=(34.0, 16.0),
                mist=0.003,
                level=116.0,
                settles=14.0,
                tint=(0.72, 0.56, 1.05),
            ),
            Look(
                exposure=1.25, contrast=1.14, saturation=1.0, bloom=0.12, vignette=0.24
            ),
            lamp=0.5,
            storm=1.0,
        ),
    };
}

impl Mood.mixed(other: Mood, share: float) -> Mood {
    return Mood(
        self.sun.mixed(other.sun, share),
        self.air.mixed(other.air, share),
        self.look.mixed(other.look, share),
        self.lamp + (other.lamp - self.lamp) * share,
        self.storm + (other.storm - self.storm) * share,
    );
}

impl nearest(at: tuple[float, float, float]) -> Land {
    (x, y, z) = at;
    best = LANDS[0];
    near = 1.0e9;
    for land in LANDS {
        (lx, ly, lz) = land.at;
        off = math.dist((x, y * 3.0, z), (lx, ly * 3.0, lz));
        if off < near {
            (near, best) = (off, land);
        }
    }
    return best;
}
