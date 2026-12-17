local _, ns = ...

-- Verzauberungen und Gegenstände, die es beim NPC bzw. per Quest gibt für WoW: Forever.
--
-- Schlüssel = ID des Eintrags (über alle Abschnitte eindeutig).
--   kind = "spell": Spell-ID der Verzauberung bzw. des Herstellungszaubers
--   kind = "item":  Item-ID des Gegenstands (Arkanum, Mantel, Rüstungsset, Schildstachel, Gegengewicht)
-- Namen: nameDE = deutscher Name laut Forever-Datenbank. Nichts wird geraten.
-- Rezept-/Formel-IDs sind bewusst NICHT enthalten (hier zählt die Verzauberung selbst).
--   npc = "Name", zone = "Ort" (optional): NPC und Fundort; ohne Angabe zeigt das Rezeptbuch "?".

ns.NPCEnchants = {
    [5421] = { nameDE = "Feuerverzauberung", kind = "item", npc = "Sigrun Ironhew", zone = "Ödland" },
    [11645] = { nameDE = "Geringes Arkanum der Gier", kind = "item", npc = "Mathredis Firestar", zone = "Brennende Steppe" },
    [11646] = { nameDE = "Geringes Arkanum der Gier", kind = "item", npc = "Mathredis Firestar", zone = "Brennende Steppe" },
    [11649] = { nameDE = "Geringes Arkanum der Gier", kind = "item", npc = "Mathredis Firestar", zone = "Brennende Steppe" },
    [11647] = { nameDE = "Geringes Arkanum der Gier", kind = "item", npc = "Mathredis Firestar", zone = "Brennende Steppe" },
    [11648] = { nameDE = "Geringes Arkanum der Gier", kind = "item", npc = "Mathredis Firestar", zone = "Brennende Steppe" },
    [18172] = { nameDE = "Naturmantel der Dämmerung", kind = "item", npc = "Rüstmeisterin Miranda Knackschloss", zone = "Östliche Pestländer" },
    [18169] = { nameDE = "Flammenmantel der Dämmerung", kind = "item", npc = "Rüstmeisterin Miranda Knackschloss", zone = "Östliche Pestländer" },
    [18173] = { nameDE = "Schattenmantel der Dämmerung", kind = "item", npc = "Rüstmeisterin Miranda Knackschloss", zone = "Östliche Pestländer" },
    [18182] = { nameDE = "Chromatischer Mantel der Dämmerung", kind = "item", npc = "Rüstmeisterin Miranda Knackschloss", zone = "Östliche Pestländer" },
    [18330] = { nameDE = "Arkanum des Fokus", kind = "item", npc = "Hüter des Wissens Lydros", zone = "Düsterbruch Nord" },
    [18329] = { nameDE = "Arkanum der Schnelligkeit", kind = "item", npc = "Hüter des Wissens Lydros", zone = "Düsterbruch Nord" },
}
-- Hinweis: 18329 (Arkanum der Schnelligkeit) steht in der Tabelle teils als NPC, teils als Quest (Furor Kopf).
