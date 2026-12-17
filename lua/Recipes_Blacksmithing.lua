local _, ns = ...

-- Rezeptbuch Schmiedekunst (blacksmithing) für WoW: Forever.
--
-- Schlüssel = Spell-ID des Herstellungszauber (die ID, die der Client im Berufsfenster liefert).
-- Format je Eintrag:
--   [spellId] = { name = "<englisch>", nameDE = "<deutsch>", skill = <benötigte Fertigkeit>, priority = 1-3 },
--     priority: 3 = sehr gefragt, 2 = gefragt, 1 = nützlich
--
-- Regel: Es kommen nur Einträge hinein, deren Spell-ID und Namen aus dem Spiel oder aus einer
-- Forever-Datenbank (Wowhead/Wago, Stand 1.60.1) belegt sind. Nichts wird geraten oder aus dem
-- Gedächtnis ergänzt. Die Einträge werden im Spiel mit der Rezeptliste des Berufsfensters abgeglichen.

ns.Recipes = ns.Recipes or {}

ns.Recipes.blacksmithing = {
}
