local _, ns = ...

-- Best-in-Slot-Verzauberungen je Klasse und Spezialisierung (WoW: Forever).
--
-- Nur die Zuordnung Klasse -> Spec -> Slot -> IDs. Die IDs stehen in lua\Recipes.lua
-- (ns.Recipes.<beruf>) bzw. lua\NPCEnchants.lua (ns.NPCEnchants).
-- Reihenfolge je Slot: beste Wahl zuerst, danach die Alternativen.
-- Quelle: Wowhead-Forever-Guides (Krieger).

ns.BiSEnchants = ns.BiSEnchants or {}

-- Weitere Klassen: einfach als ns.BiSEnchants.<KLASSE> = { <spec> = { ... } } ergänzen (Klassen-Token wie WARRIOR, PALADIN ...).
ns.BiSEnchants.WARRIOR = {
    protection = {
        head = { 11646, 11645 },
        shoulders = { 18182, 18172 },
        neck = { 1249060, 1249059, 1249019 },
        back = { 1219587, 20015 },
        chest = { 20026, 20025, 15564, 252488 },
        wrists = { 20011, 1248665, 20010, 1248599 },
        hands = { 20012, 1248640, 15564, 252488 },
        legs = { 11646, 11645, 15564, 252488 },
        feet = { 20020, 1328948, 15564, 20023, 252488 },
        weapon = { 23800, 1248760, 20034, 13898, 23799, 5421 },
        shield = { 20017, 13817, 13689, 12645, 7967 },
    },
    arms = {
        head = { 18329, 11645 },
        shoulders = { 18182, 18172 },
        neck = { 1249019 },
        back = { 1219587 },
        chest = { 20025, 13941 },
        wrists = { 20010 },
        hands = { 1248640, 20013 },
        legs = { 18329, 11645 },
        feet = { 1328948, 20023 },
        weapon = { 20034, 20030, 6043 },
    },
    fury = {
        head = { 18329 },
        shoulders = { 18182 },
        neck = { 1249019 },
        back = { 1219587 },
        chest = { 20025 },
        wrists = { 20010 },
        hands = { 20013 },
        legs = { 18329 },
        feet = { 1328948 },
        weapon = { 20034 },
    },
}

-- Druide: Quelle ist die vom Nutzer geprüfte Tabelle (Wowhead-Forever-Guides).
ns.BiSEnchants.DRUID = {
    balance = {
        head = { 18330 },
        shoulders = { 18172, 18173, 18169 },
        neck = { 1249057 },
        back = { 20014, 13746 },
        chest = { 252487 },
        wrists = { 1220624 },
        hands = { 1213626, 1248645 },
        legs = { 18330 },
        feet = { 252487 },
        weapon = { 1219580, 1248607, 1248805, 22749 },
    },
    feral = {
        head = { 11646, 11645 },
        shoulders = { 18182 },
        neck = { 1249060, 1249019 },
        back = { 20015, 1219587 },
        chest = { 15564, 20026, 20025, 252488 },
        wrists = { 1248665, 20011, 20010, 1248599 },
        hands = { 15564, 252488, 1248640, 25080 },
        legs = { 15564, 11645, 252488 },
        feet = { 15564, 252488, 1328948 },
        weapon = { 1248760, 27837, 20034, 20030, 6043, 5421 },
    },
    restoration = {
        head = { 11648, 18330 },
        shoulders = { 18182 },
        neck = { 1249058, 1249057 },
        back = { 20014, 20015 },
        chest = { 20025, 252487 },
        wrists = { 23802, 1248498 },
        hands = { 252487 },
        legs = { 11648 },
        feet = { 1328948, 20024, 252487 },
        weapon = { 1248757, 1248636, 22750 },
        shield = { 1219578, 1219579 },
    },
}

-- Priester: Heilig und Schatten laut Wowhead-Forever-Guides. Disziplin: Der Wowhead-Guide hat noch keine
-- Level-60-Liste, daher stammt sie von ConquestCapped (conquestcapped.com, gegen die Forever-Daten geprüft).
ns.BiSEnchants.PRIEST = {
    discipline = {
        head = { 18330, 11645 },
        shoulders = { 18182 },
        neck = { 1249058 },
        back = { 20014, 13794 },
        chest = { 20028, 20025 },
        wrists = { 23802, 23801 },
        hands = { 13948 },
        legs = { 18330, 11645 },
        feet = { 20024, 13687 },
        weapon = { 23803, 1248757, 1248636, 20036 },
        shield = { 1219579 },
    },
    holy = {
        head = { 11649, 18330 },
        shoulders = { 18182 },
        neck = { 1249058 },
        back = { 20014 },
        chest = { 20025, 252487 },
        wrists = { 23802, 1248498 },
        hands = { 13948, 252487 },
        legs = { 11649, 18330 },
        feet = { 1328948, 252487 },
        weapon = { 1248757, 1248636 },
        shield = { 1219578, 1219579 },
    },
    shadow = {
        head = { 18330 },
        shoulders = { 18173 },
        neck = { 1249057 },
        back = { 20014, 13522 },
        chest = { 252487 },
        wrists = { 1220624 },
        hands = { 252487 },
        legs = { 18330, 252487 },
        feet = { 252487, 1328948 },
        weapon = { 1219580, 1248757 },
        shield = { 1219579 },
    },
}

-- Paladin: Schutz laut Wowhead-Forever-Guide. Heilig und Vergeltung: Der Wowhead-Guide hat noch keine
-- Level-60-Liste. Heilig stammt von Method (method.gg) und ConquestCapped (conquestcapped.com),
-- Vergeltung von ConquestCapped.
ns.BiSEnchants.PALADIN = {
    holy = {
        head = { 18330 },
        shoulders = { 18182 },
        neck = { 1249058 },
        back = { 20014 },
        chest = { 20028 },
        wrists = { 23802 },
        hands = { 13948, 25079 },
        legs = { 18330 },
        feet = { 252487, 20024 },
        weapon = { 22750, 23803 },
        shield = { 1220623, 1219579 },
    },
    protection = {
        head = { 11646, 18330 },
        shoulders = { 18182, 18172 },
        neck = { 1249060, 1249059, 1249057 },
        back = { 1219587, 20015 },
        chest = { 20026, 15564, 252487, 20025 },
        wrists = { 1248665, 20011, 1220624, 20010 },
        hands = { 15564, 20012, 1213622, 1248640 },
        legs = { 11646, 15564, 18330, 252487 },
        feet = { 20020, 15564, 252487, 1328948 },
        weapon = { 23800, 1248760, 20034, 13898, 5421 },
        shield = { 20017, 13689, 12645, 7967 },
    },
    retribution = {
        head = { 11645 },
        shoulders = { 18182 },
        neck = { 1249019 },
        back = { 13882 },
        chest = { 20025 },
        wrists = { 20010 },
        hands = { 20013, 1213622 },
        legs = { 11645 },
        feet = { 20023 },
        weapon = { 20034, 1219580 },
    },
}

-- Schurke: ConquestCapped (conquestcapped.com). Der Wowhead-Guide hat nur eine Leveln-Liste ohne Level 60.
-- Schultern: Chromatischer Mantel der Dämmerung (wie bei den anderen Klassen). Nebenhand-Schild gibt es beim Schurken nicht. Waffe fasst Haupt- und Nebenhand zusammen.
ns.BiSEnchants.ROGUE = {
    assassination = {
        head = { 18329, 11647 },
        shoulders = { 18182 },
        neck = { 1249059 },
        back = { 1219587, 13882 },
        chest = { 20025, 13941 },
        wrists = { 1248599, 1248500 },
        hands = { 20012 },
        legs = { 18329, 11647 },
        feet = { 20023 },
        weapon = { 20034, 23800, 20031 },
    },
    combat = {
        head = { 18329, 11647 },
        shoulders = { 18182 },
        neck = { 1249059 },
        back = { 1219587, 13882 },
        chest = { 20025, 13941 },
        wrists = { 1248599, 1248500 },
        hands = { 20012 },
        legs = { 18329, 11647 },
        feet = { 20023, 13890 },
        weapon = { 20034, 23800, 20031 },
    },
    subtlety = {
        head = { 18329, 11647 },
        shoulders = { 18182 },
        neck = { 1249059 },
        back = { 1219587, 13882 },
        chest = { 20025, 13941 },
        wrists = { 1248599, 1248500 },
        hands = { 20012 },
        legs = { 18329, 11647 },
        feet = { 20023, 13890 },
        weapon = { 20034, 23800, 20031 },
    },
}

-- Schamane: ConquestCapped (conquestcapped.com). Der Wowhead-Guide hat nur eine Leveln-Liste ohne Level 60.
-- Schultern: Chromatischer Mantel der Dämmerung (keine Quelle nennt Schultern, Vorgabe wie bei den anderen Klassen).
ns.BiSEnchants.SHAMAN = {
    elemental = {
        head = { 18330, 11649 },
        shoulders = { 18182 },
        neck = { 1249057 },
        back = { 25084, 20014 },
        chest = { 252487, 20025 },
        wrists = { 1220624, 1248661 },
        hands = { 1248645, 252487 },
        legs = { 18330, 252487 },
        feet = { 252487, 20020 },
        weapon = { 22749, 1248805, 1219580 },
        shield = { 1219579 },
    },
    enhancement = {
        head = { 18329, 11645 },
        shoulders = { 18182 },
        neck = { 1249019 },
        back = { 1219587, 25084 },
        chest = { 20025 },
        wrists = { 20010 },
        hands = { 1248640, 13948 },
        legs = { 18329, 252488 },
        feet = { 20023, 252488 },
        weapon = { 1248805, 1248757, 20034 },
    },
    restoration = {
        head = { 18330, 11649 },
        shoulders = { 18182 },
        neck = { 1249058, 1249057 },
        back = { 25084, 20014 },
        chest = { 20028, 252487 },
        wrists = { 23802, 1248498 },
        hands = { 13948, 252487 },
        legs = { 18330, 252487 },
        feet = { 20024, 13890 },
        weapon = { 23803, 1248757, 1248636, 20036 },
        shield = { 1219579 },
    },
}

-- Jäger: Wowhead-Forever (Treffsicherheit, Überleben; Patch 1.60.1) und ConquestCapped (Tierherrschaft, Budget-Optionen).
-- Schultern: Chromatischer Mantel der Dämmerung (keine Quelle nennt Schultern, Vorgabe wie bei den anderen Klassen).
-- Zielfernrohre (Fernkampf): Beruf Ingenieurskunst ist abgeleitet, Wowhead nennt nur "hergestellt".
ns.BiSEnchants.HUNTER = {
    beastmastery = {
        head = { 11647 },
        shoulders = { 18182 },
        neck = { 1249059 },
        back = { 1219587, 13882 },
        chest = { 20025, 13941 },
        wrists = { 1248599, 1248500 },
        hands = { 20012 },
        legs = { 11647 },
        feet = { 20023 },
        weapon = { 27837, 1248510 },
        ranged = { 10548, 10546 },
    },
    marksmanship = {
        head = { 11647 },
        shoulders = { 18182 },
        neck = { 1249059 },
        back = { 1219587 },
        chest = { 20025 },
        wrists = { 1248599 },
        hands = { 20012 },
        legs = { 11647 },
        feet = { 20023 },
        weapon = { 27837 },
        ranged = { 10548, 10546 },
    },
    survival = {
        head = { 18329, 11647 },
        shoulders = { 18182 },
        neck = { 1249059 },
        back = { 1219587 },
        chest = { 20025 },
        wrists = { 1248599 },
        hands = { 13948, 20012 },
        legs = { 18329, 11647 },
        feet = { 20023 },
        weapon = { 27837, 23800 },
        ranged = { 10548 },
    },
}

-- Magier: Wowhead-Forever (Patch 1.60.1, ohne eigenen Level-60-Abschnitt) zuerst, danach ConquestCapped (conquestcapped.com).
-- Schultern: Chromatischer Mantel der Dämmerung (keine Quelle nennt Schultern, Vorgabe wie bei den anderen Klassen).
-- Rücken: nur ConquestCapped. Waffe fasst Einhand und Zweihand zusammen.
ns.BiSEnchants.MAGE = {
    frost = {
        head = { 18330 },
        shoulders = { 18182 },
        neck = { 1249057 },
        back = { 25084, 20014 },
        chest = { 20028, 252487, 20025 },
        wrists = { 1220624, 1248661 },
        hands = { 1213626, 252487, 13948 },
        legs = { 18330, 252487 },
        feet = { 1328948, 252487 },
        weapon = { 1219580, 1248805, 22749, 1248607 },
        shield = { 1219579 },
    },
    arcane = {
        head = { 18330 },
        shoulders = { 18182 },
        neck = { 1249057 },
        back = { 25084, 20014 },
        chest = { 252487, 20028, 20025 },
        wrists = { 1220624, 1248661 },
        hands = { 252487, 1213626, 13948 },
        legs = { 18330, 252487 },
        feet = { 252487, 1328948, 20020 },
        weapon = { 1219580, 1248805, 22749, 1248607 },
        shield = { 1219579 },
    },
    fire = {
        head = { 18330 },
        shoulders = { 18182 },
        neck = { 1249057 },
        back = { 25084, 20014 },
        chest = { 252487, 20025 },
        wrists = { 1220624, 1248661 },
        hands = { 13948, 252487 },
        legs = { 18330, 252487 },
        feet = { 1328948, 252487 },
        weapon = { 1219580, 1248805, 22749, 1248607 },
        shield = { 1219579 },
    },
}

-- Hexenmeister: Wowhead-Forever (eigener Level-60-Abschnitt), Waffe 22749 zusätzlich von ConquestCapped (conquestcapped.com).
-- Schultern: Chromatischer Mantel der Dämmerung (keine Quelle nennt Schultern, Vorgabe wie bei den anderen Klassen).
-- Waffe fasst Einhand und Zweihand zusammen.
ns.BiSEnchants.WARLOCK = {
    affliction = {
        head = { 18330 },
        shoulders = { 18182 },
        neck = { 1249057 },
        back = { 20014, 13746 },
        chest = { 252487, 20028 },
        wrists = { 1220624, 1248498 },
        hands = { 252487, 13948 },
        legs = { 18330, 252487 },
        feet = { 1328948, 252487 },
        weapon = { 1248805, 1219580, 1248607, 22749 },
        shield = { 1219577 },
    },
    demonology = {
        head = { 18330 },
        shoulders = { 18182 },
        neck = { 1249057 },
        back = { 20014, 13746 },
        chest = { 252487, 20028 },
        wrists = { 1220624, 1248498 },
        hands = { 13948, 252487 },
        legs = { 18330, 252487 },
        feet = { 1328948, 252487 },
        weapon = { 1248805, 1219580, 1248607, 22749 },
        shield = { 1219577 },
    },
    destruction = {
        head = { 18330 },
        shoulders = { 18182 },
        neck = { 1249057 },
        back = { 20014, 13746 },
        chest = { 252487, 20028 },
        wrists = { 1220624, 1248498 },
        hands = { 13948, 252487 },
        legs = { 18330, 252487 },
        feet = { 1328948, 252487 },
        weapon = { 1248805, 1219580, 1248607, 22749 },
        shield = { 1219577 },
    },
}
