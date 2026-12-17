local _, ns = ...

-- Rezeptbuch aller Berufe für WoW: Forever.
--
-- Schlüssel = ID des Eintrags (über alle Abschnitte eindeutig).
--   kind = "spell": Spell-ID der Verzauberung bzw. des Herstellungszaubers
--   kind = "item":  Item-ID des Gegenstands (Arkanum, Mantel, Rüstungsset, Schildstachel, Gegengewicht)
-- Namen: nameDE = deutscher Name laut Forever-Datenbank. Nichts wird geraten.
-- formula = Item-ID der Formel, die die Verzauberung lehrt (nur wo auf Wowhead Forever geprüft).
--   Sie dient nur zur Anzeige der Qualität des Rezepts; ohne formula wird keine Qualität angezeigt.

ns.Recipes = ns.Recipes or {}

-- Berufe sind getrennt; NPC-Verzauberungen stehen in lua\NPCEnchants.lua.

-- Verzauberkunst
ns.Recipes.enchanting = {
    [13689] = { nameDE = "Schild - Geringes Blocken", kind = "spell" },
    [13817] = { nameDE = "Schild - Ausdauer", kind = "spell", formula = 11202 },
    [13898] = { nameDE = "Waffe - Feurige Waffe", kind = "spell", formula = 11207 },
    [13941] = { nameDE = "Brust - Werte", kind = "spell" },
    [20010] = { nameDE = "Armschiene - Überragende Stärke", kind = "spell", formula = 16246 },
    [20011] = { nameDE = "Armschiene - Überragende Ausdauer", kind = "spell", formula = 16251 },
    [20012] = { nameDE = "Handschuhe - Große Beweglichkeit", kind = "spell" },
    [20013] = { nameDE = "Handschuhe - Große Stärke", kind = "spell", formula = 16244 },
    [20015] = { nameDE = "Umhang - Überragende Verteidigung", kind = "spell", formula = 16224 },
    [20017] = { nameDE = "Schild - Große Ausdauer", kind = "spell", formula = 16217 },
    [20020] = { nameDE = "Stiefel - Große Ausdauer", kind = "spell", formula = 16215 },
    [20023] = { nameDE = "Stiefel - Große Beweglichkeit", kind = "spell", formula = 16245 },
    [20025] = { nameDE = "Brust - Große Werte", kind = "spell", formula = 16253 },
    [20026] = { nameDE = "Brust - Erhebliche Ausdauer", kind = "spell" },
    [20030] = { nameDE = "Zweihandwaffe - Überragender Einschlag", kind = "spell" },
    [20034] = { nameDE = "Waffe - Kreuzfahrer", kind = "spell", formula = 16252 },
    [23799] = { nameDE = "Waffe - Stärke", kind = "spell" },
    [23800] = { nameDE = "Waffe - Beweglichkeit", kind = "spell" },
    [1219587] = { nameDE = "Umhang - Beweglichkeit", kind = "spell" },
    [1248599] = { nameDE = "Armschiene - Überragende Beweglichkeit", kind = "spell" },
    [1248640] = { nameDE = "Handschuhe - Überragende Stärke", kind = "spell" },
    [1248665] = { nameDE = "Armschiene - Überragende Abwehr", kind = "spell" },
    [1248760] = { nameDE = "Waffe - Erholung", kind = "spell" },
    [1249019] = { nameDE = "Halskette - Stärke", kind = "spell" },
    [1249059] = { nameDE = "Halskette - Beweglichkeit", kind = "spell" },
    [1249060] = { nameDE = "Halskette - Abwehr", kind = "spell" },
    [1328948] = { nameDE = "Stiefel - Geschwindigkeit", kind = "spell" },
}

-- Schmiedekunst
ns.Recipes.blacksmithing = {
    [6043] = { nameDE = "Eisengegengewicht", kind = "item" },
    [7967] = { nameDE = "Mithrilschildstachel", kind = "item" },
    [12645] = { nameDE = "Thoriumschildstachel", kind = "item" },
}

-- Lederverarbeitung
ns.Recipes.leatherworking = {
    [15564] = { nameDE = "Unverwüstliches Rüstungsset", kind = "item" },
    [252488] = { nameDE = "Kraftvolles unverwüstliches Rüstungsset", kind = "item" },
}

-- Alchemie
ns.Recipes.alchemy = {
}

-- Schneiderei
ns.Recipes.tailoring = {
}

-- Ingenieurskunst
ns.Recipes.engineering = {
}
