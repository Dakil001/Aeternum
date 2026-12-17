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
