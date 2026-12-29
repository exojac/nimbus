graph layers {
    """What is known of the world and the player: what is there, and what was earned."""
    layer lore { parts | tale | lands; }

    """Everyone and everything that moves by the rules: hero, creatures, boss, finds."""
    layer cast { hero | orbs | foes | boss | finds | glow | tracks; }

    rules | screen | main | trial | page;
}

graph spaces {
    space desktop: native { entry main; trial; }
    space web: wasm { entry main; }
    space page: browser { entry page; }

    app Nimbus { serve page, web; }

    app Nimbus_desktop { run desktop; }
}

graph import {
    edge Lore: lore --> cast | screen | rules | main;
    edge Cast: cast --> screen | rules | trial;

    parts ++> main {
        Moon,
        Glim,
        Heart,
        Gift,
        Bench,
        Foe,
        Crystal,
        Bell,
        Piece,
        Spring,
        Talk,
        Gate,
        Tyrant,
    }
    tale ++> hero { Tale, STEP, LIGHT }
    tale ++> orbs | boss { STEP }
    tale ++> foes { STEP, LIGHT }
    tale ++> finds { Tale, STEP, LIGHT }
    tale ++> screen { Tale, LIGHT }
    tale ++> rules { Tale, STEP, PICTURES }
    tale ++> glow { STEP }
    lands ++> glow { Mood }
    lands ++> rules { Mood, nearest }
    hero ++> orbs | foes | boss | finds { Hero, Blow }
    hero ++> screen | rules { Hero }
    hero ++> glow { Hero }
    hero ++> tracks { Hero }
    tracks ++> rules { Tracks }
    glow ++> rules { Glow }
    orbs ++> foes | boss | rules { Orbs }
    foes ++> finds | rules { Foes }
    boss ++> rules { Boss }
    finds ++> rules { Finds }
    screen ++> rules { Screen }
    rules ++> main { Nimbus, KEYS, BUTTONS }
    main ++> trial { world }
    rules ++> trial { Nimbus, KEYS, MOONS }
    hero ++> trial { Hero }
}
