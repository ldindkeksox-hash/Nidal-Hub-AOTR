# Nidal Hub — Attack on Titan Revolution

This is the first UI foundation for a separate AOTR version of Nidal Hub. It reuses the Nidal visual language from the Blox Fruits hub while keeping this project independent.

## Current UI sections

- **Home** — landing page and shortcuts
- **Missions** — auto start, retry, cutscene and chest control layout
- **Combat** — ODM/titan combat option layout
- **Visuals** — Titan ESP and Nape ESP layout
- **Movement** — movement mode, speed and height layout
- **Raids** — raid start/retry layout
- **Loadout** — Families, Perks, Artifacts, Memories, equipment and skills roadmap
- **Stats** — player and session display options
- **Misc** — utility options
- **Settings** — Nidal themes, transparency, keybind, mini dashboard, config and named profiles

## Important build status

This is a **UI-only foundation**. Game-specific toggles are placeholders and do not yet automate missions, combat, movement, raids, ESP, or modify player/game state. Those modules should only be implemented after the current AOTR client data and supported game flows have been inspected and verified.

## UI dependency

The script loads the existing WindUI backend from:

`https://raw.githubusercontent.com/ldindkeksox-hash/UI/main/ui.lua`

## Reference menus used for category research

The section names were informed by publicly listed AOTR script-menu layouts; no third-party script source was copied into this project:

- Tekkit Hub feature list: https://attackontitanrevolutionscripts.com/script/tekkit-hub/
- Lunar Hub feature list: https://scriptblox.com/script/Attack-on-Titan-Revolution-Lunar-Hub-or-Kill-From-Above-Nape-ESP-Auto-Mission-MORE-233894
- Official AOTR game listing: https://www.roblox.com/games/13379208636/Attack-on-Titan-Revolution