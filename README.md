# Aeternum

Eigenständiges World-of-Warcraft-Addon für die Allianz-Gilde **Ordo Aeternum** auf **WoW: Forever (EU)** (`## Interface: 16001`).

## Projektstruktur

```text
Aeternum/
├── .github/workflows/release.yml
├── .gitignore
├── .pkgmeta
├── README.md
├── Aeternum.toc
├── Data.lua          (generiert, bleibt im Hauptordner)
├── Blizzdata.lua     (generiert, bleibt im Hauptordner)
├── lua/              (Kern, Daten und Rezeptbuch)
│   ├── Core.lua, Roster.lua, Sync.lua, Professions.lua, VersionCheck.lua
│   ├── NPCs.lua, RaidProgress.lua, Chests.lua
│   └── Recipes.lua, NPCEnchants.lua, BiS_Enchants.lua (Rezeptbuch-Sync: Modules/RecipeBook.lua)
├── Media/
├── UI/
└── Modules/
```

## Architektur-Überblick

- **Privater Namespace:** Alle Dateien teilen sich den Addon-Namespace via `local _, ns = ...`.
- **Guild-Guard:** `lua/Core.lua` prüft bei `PLAYER_LOGIN` und `PLAYER_GUILD_UPDATE`, ob der Charakter Mitglied von `Ordo Aeternum` ist (`GetGuildInfo("player") == "Ordo Aeternum"`), bevor Module initialisiert werden.
- **Datenfluss:** Statischer Export über `Data.lua` (UTF-8 ohne BOM, LF, Schema-Version 1).

## Release-Pipeline (CurseForge)

Releases werden automatisch über GitHub Actions (`.github/workflows/release.yml`) mit `BigWigsMods/packager@v2` gebaut und hochgeladen, sobald ein Git-Tag im Format `v*` (z. B. `v0.1.0`) gepusht wird.

### Voraussetzungen vor dem ersten Release-Tag

1. Die numerische CurseForge-Projekt-ID in `Aeternum.toc` bei `## X-Curse-Project-ID:` eintragen.
2. Das GitHub-Repository-Secret `CF_API_TOKEN` unter **Settings → Secrets and variables → Actions** hinterlegen.
