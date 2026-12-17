local _, ns = ...

-- Schatztruhen für den Schatzjäger-Zähler (aus AchievementsClassic übernommen).
-- Der Schlüssel ist die GameObject-Eintrags-ID der Truhe. Sie wird aus der GUID der Lootquelle
-- gelesen: GameObject-0-<Server>-<Instanz>-<Zone>-<ID>-<Spawn>.
-- Nur diese Liste zählt (keine Schlosskisten, Beutelsäcke, Relikttruhen oder Angelbeute).
--
-- ns.Chests[ID] = { kind = "outdoor" | "dungeon", variants = Truhenarten der Gruppe, name = Name (falls bekannt) }
-- Fehlt eine Truhe, die gezählt werden soll, genügt es, ihre ID hier einzutragen.
-- Diese Datei ist generiert; Änderungen am Datenbestand bitte im Generator vornehmen.

ns.Chests = {
    [2843] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [2844] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [2846] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [2847] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [2849] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [2850] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [2852] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [2855] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [2857] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [3715] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [4149] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [74447] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [74448] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [75293] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [75295] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [75296] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [75297] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [75298] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [75299] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [75300] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [105578] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [105579] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [105581] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [106318] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [106319] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [111095] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [131978] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [153451] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [153453] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [153454] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants" },
    [153462] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [153463] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [153464] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [153465] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [153468] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [153469] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants" },
    [164910] = { kind="outdoor", variants="Battered/Tattered/Solid/Ornate variants", name="Ornate Chest" },
    [179564] = { kind="dungeon", variants="Large Battered/Solid/Iron Bound/Mithril Bound variants", name="Gordok Tribute" },
}
