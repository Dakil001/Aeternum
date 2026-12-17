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
    [13522] = { nameDE = "Umhang - Geringer Schattenwiderstand", kind = "spell" },
    [13687] = { nameDE = "Stiefel - Geringe Willenskraft", kind = "spell" },
    [13689] = { nameDE = "Schild - Geringes Blocken", kind = "spell" },
    [13746] = { nameDE = "Umhang - Große Verteidigung", kind = "spell" },
    [13794] = { nameDE = "Umhang - Widerstand", kind = "spell" },
    [13817] = { nameDE = "Schild - Ausdauer", kind = "spell", formula = 11202 },
    [13882] = { nameDE = "Umhang - Geringe Beweglichkeit", kind = "spell" },
    [13890] = { nameDE = "Stiefel - Schwaches Tempo", kind = "spell" },
    [13898] = { nameDE = "Waffe - Feurige Waffe", kind = "spell", formula = 11207 },
    [13941] = { nameDE = "Brust - Werte", kind = "spell" },
    [13948] = { nameDE = "Handschuhe - Schwaches Tempo", kind = "spell" },
    [20010] = { nameDE = "Armschiene - Überragende Stärke", kind = "spell", formula = 16246 },
    [20011] = { nameDE = "Armschiene - Überragende Ausdauer", kind = "spell", formula = 16251 },
    [20012] = { nameDE = "Handschuhe - Große Beweglichkeit", kind = "spell" },
    [20013] = { nameDE = "Handschuhe - Große Stärke", kind = "spell", formula = 16244 },
    [20014] = { nameDE = "Umhang - Großer Widerstand", kind = "spell" },
    [20015] = { nameDE = "Umhang - Überragende Verteidigung", kind = "spell", formula = 16224 },
    [20017] = { nameDE = "Schild - Große Ausdauer", kind = "spell", formula = 16217 },
    [20020] = { nameDE = "Stiefel - Große Ausdauer", kind = "spell", formula = 16215 },
    [20023] = { nameDE = "Stiefel - Große Beweglichkeit", kind = "spell", formula = 16245 },
    [20024] = { nameDE = "Stiefel - Willenskraft", kind = "spell" },
    [20025] = { nameDE = "Brust - Große Werte", kind = "spell", formula = 16253 },
    [20026] = { nameDE = "Brust - Erhebliche Ausdauer", kind = "spell" },
    [20028] = { nameDE = "Brust - Erhebliche Intelligenz", kind = "spell" },
    [20030] = { nameDE = "Zweihandwaffe - Überragender Einschlag", kind = "spell" },
    [20031] = { nameDE = "Waffe - Überragendes Schlagen", kind = "spell" },
    [20034] = { nameDE = "Waffe - Kreuzfahrer", kind = "spell", formula = 16252 },
    [20036] = { nameDE = "Zweihandwaffen - Erhebliche Intelligenz", kind = "spell" },
    [22749] = { nameDE = "Waffe - Zauberkraft", kind = "spell" },
    [22750] = { nameDE = "Waffe - Heilkraft", kind = "spell" },
    [23799] = { nameDE = "Waffe - Stärke", kind = "spell" },
    [23800] = { nameDE = "Waffe - Beweglichkeit", kind = "spell" },
    [23801] = { nameDE = "Armschiene - Manaregeneration", kind = "spell" },
    [23802] = { nameDE = "Armschiene - Heilkraft", kind = "spell" },
    [23803] = { nameDE = "Waffe - Mächtige Willenskraft", kind = "spell" },
    [25079] = { nameDE = "Handschuhe - Heilkraft", kind = "spell" },
    [25080] = { nameDE = "Handschuhe - Überragende Beweglichkeit", kind = "spell" },
    [25084] = { nameDE = "Umhang - Feingefühl", kind = "spell" },
    [27837] = { nameDE = "Zweihandwaffen - Beweglichkeit", kind = "spell" },
    [1213622] = { nameDE = "Handschuhe - Heilige Kraft", kind = "spell" },
    [1213626] = { nameDE = "Handschuhe - Arkane Macht", kind = "spell" },
    [1219577] = { nameDE = "Schildhand - Überragende Intelligenz", kind = "spell" },
    [1219578] = { nameDE = "Schildhand - Ausgezeichnete Willenskraft", kind = "spell" },
    [1219579] = { nameDE = "Schildhand - Weisheit", kind = "spell" },
    [1219580] = { nameDE = "Zweihandwaffe - Zauberschlag", kind = "spell" },
    [1219587] = { nameDE = "Umhang - Beweglichkeit", kind = "spell" },
    [1220623] = { nameDE = "Schild - Kritische Trefferchance", kind = "spell" },
    [1220624] = { nameDE = "Armschiene - Große Zaubermacht", kind = "spell" },
    [1248498] = { nameDE = "Armschiene - Geringere Heilkraft", kind = "spell" },
    [1248500] = { nameDE = "Armschiene - Große Beweglichkeit", kind = "spell" },
    [1248510] = { nameDE = "Zweihandwaffe - Geringe Beweglichkeit", kind = "spell" },
    [1248599] = { nameDE = "Armschiene - Überragende Beweglichkeit", kind = "spell" },
    [1248607] = { nameDE = "Mächtige Zauberkraft", kind = "spell" },
    [1248636] = { nameDE = "Zweihandwaffe – Mächtige Heilkraft", kind = "spell" },
    [1248640] = { nameDE = "Handschuhe - Überragende Stärke", kind = "spell" },
    [1248645] = { nameDE = "Handschuhe - Natürliche Macht", kind = "spell" },
    [1248661] = { nameDE = "Armschiene - Überragende Intelligenz", kind = "spell" },
    [1248665] = { nameDE = "Armschiene - Überragende Abwehr", kind = "spell" },
    [1248757] = { nameDE = "Waffe - Einsicht", kind = "spell" },
    [1248760] = { nameDE = "Waffe - Erholung", kind = "spell" },
    [1248805] = { nameDE = "Waffe - Offenbarung", kind = "spell" },
    [1249019] = { nameDE = "Halskette - Stärke", kind = "spell" },
    [1249057] = { nameDE = "Halskette - Zaubermacht", kind = "spell" },
    [1249058] = { nameDE = "Halskette - Heilkraft", kind = "spell" },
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
    [252487] = { nameDE = "Mystisches unverwüstliches Rüstungsset", kind = "item" },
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
    [10546] = { nameDE = "Tödliches Zielfernrohr", kind = "item" },
    [10548] = { nameDE = "Heckenschützen-Zielfernrohr", kind = "item" },
}
