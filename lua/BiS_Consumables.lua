local _, ns = ...

-- Beste Verbrauchsgüter (Fläschchen, Elixiere, Tränke) je Klasse und Spec für WoW: Forever.
-- ns.BiSConsumables.<KLASSE>.<spec> = { flask = { IDs }, elixir = { IDs }, potion = { IDs } }, beste Wahl zuerst.
-- Alle Einträge sind Gegenstände (Item-IDs); Namen stehen in lua\Recipes.lua (Alchemie).
--
-- Quelle: Wowhead-Forever-Guides "Enchants & Consumables" der jeweiligen Spec (Raid-Abschnitt, nur Alchemie-Gegenstände:
-- ohne Juju, Runen, Öle, Essen und Gesundheitssteine).
-- Wo der Wowhead-Guide der Spec nur Leveln-Listen hat, steht die Rolle von Method (method.gg, Best Alchemy Consumables):
-- Krieger Waffen und Furor, Schurke (alle Specs), Jäger Tierherrschaft (Nahkampf), Priester Disziplin und
-- Schamane Wiederherstellung (Heiler). Das ist je Spec vermerkt.

ns.BiSConsumables = ns.BiSConsumables or {}

ns.BiSConsumables.WARRIOR = {
    protection = { flask = { 274275, 13510 }, elixir = { 250329, 13452, 250351, 250328 }, potion = { 13442, 250943, 13446, 13455 } },
    -- Method (Nahkampf)
    arms = { flask = { 274274, 274275 }, elixir = { 13452, 250351, 250328 }, potion = { 13446, 13442, 250943 } },
    fury = { flask = { 274274, 274275 }, elixir = { 13452, 250351, 250328 }, potion = { 13446, 13442, 250943 } },
}

ns.BiSConsumables.PALADIN = {
    holy = { flask = { 13511 }, elixir = { 250333, 250341, 250337 }, potion = { 13444 } },
    protection = { flask = { 13510, 274275, 13512 }, elixir = { 250329, 13454, 250341, 13452, 250351, 250328 }, potion = { 13446, 250937, 13444, 18253, 13455 } },
    retribution = { flask = { 13512 }, elixir = { 13454, 21546, 13452, 250329 }, potion = { 250937, 13446, 13444 } },
}

ns.BiSConsumables.PRIEST = {
    holy = { flask = { 13511, 274274 }, elixir = { 250333, 250341, 250348 }, potion = { 13444, 250949 } },
    -- Method (Heiler)
    discipline = { flask = { 13511 }, elixir = { 250333, 250341, 13447 }, potion = { 13444, 250949, 18253 } },
    shadow = { flask = { 13512 }, elixir = { 250337, 13454, 250341, 9264 }, potion = { 250937, 13446, 13444 } },
}

ns.BiSConsumables.DRUID = {
    balance = { flask = { 13512, 274273, 274274 }, elixir = { 13454, 250343, 250337, 250341 }, potion = { 250937, 13444 } },
    feral = { flask = {}, elixir = { 13452, 250341, 250329 }, potion = { 13442, 250943, 13446, 13444 } },
    restoration = { flask = { 13511, 274274 }, elixir = { 250341, 250333, 250329 }, potion = { 13444 } },
}

-- Method (Nahkampf)
ns.BiSConsumables.ROGUE = {
    assassination = { flask = { 274274, 274275 }, elixir = { 13452, 250351, 250328 }, potion = { 13446, 13442, 250943 } },
    combat = { flask = { 274274, 274275 }, elixir = { 13452, 250351, 250328 }, potion = { 13446, 13442, 250943 } },
    subtlety = { flask = { 274274, 274275 }, elixir = { 13452, 250351, 250328 }, potion = { 13446, 13442, 250943 } },
}

ns.BiSConsumables.SHAMAN = {
    elemental = { flask = { 13512 }, elixir = { 13454, 250343, 6373, 250341 }, potion = { 13444 } },
    enhancement = { flask = { 13512 }, elixir = { 250351, 9187, 13454, 250329, 250341 }, potion = { 13444 } },
    -- Method (Heiler)
    restoration = { flask = { 13511 }, elixir = { 250333, 250341, 13447 }, potion = { 13444, 250949, 18253 } },
}

ns.BiSConsumables.HUNTER = {
    -- Method (Nahkampf)
    beastmastery = { flask = { 274274, 274275 }, elixir = { 13452, 250351, 250328 }, potion = { 250943, 13446 } },
    marksmanship = { flask = { 274274, 13511 }, elixir = { 13452, 250341, 250335 }, potion = { 250943, 13444 } },
    survival = { flask = { 274274, 274275, 13511 }, elixir = { 13452, 9206, 250341, 250335 }, potion = { 250943, 13444 } },
}

ns.BiSConsumables.MAGE = {
    frost = { flask = { 13512 }, elixir = { 13454, 250341, 250337 }, potion = { 250937, 13444 } },
    arcane = { flask = { 13512 }, elixir = { 13454, 250341, 250337 }, potion = { 250937, 13444 } },
    fire = { flask = { 13512 }, elixir = { 13454, 6373, 250341, 250337 }, potion = { 250937, 13444 } },
}

ns.BiSConsumables.WARLOCK = {
    affliction = { flask = { 13512 }, elixir = { 13454, 9264, 250337 }, potion = { 250937, 13444 } },
    demonology = { flask = { 13512 }, elixir = { 13454, 9264, 6373, 250337 }, potion = { 250937, 13444 } },
    destruction = { flask = { 13512 }, elixir = { 13454, 9264, 6373, 250337 }, potion = { 250937, 13444 } },
}
