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

## Research-based gameplay references (checked 8 December 2026)

This hub provides **in-game build advice and local UI settings only**. The Auto Mission, Auto Farm, remote Multi-Hit, ESP and movement automation features advertised by third-party executor scripts are not implemented here.

### Recommended legitimate ODM setup

- **Multi-hit perks:** Kengo (Mythic) is the strongest all-round ODM/Thunder Spear option in the reviewed perk references because it combines damage, blade durability/conservation and extra limb hits. Carnifex (Legendary) is a dedicated multi-limb option; Butcher (Epic) is a useful earlier alternative.
- **Critical damage:** the Offense Critical route is listed with +15% Critical Chance and +30% Critical Damage. It suits players who consistently land nape/weak-point hits.
- **Survival:** prioritize the Defense Endurance route (+30% Damage Reduction in the consulted skill-tree reference) and grab-escape options such as Hand Grinder or Hardy Counter when failed runs are the problem.
- **Mission progression:** a current fan guide lists Giant Forest as the highest-value Aberrant mission reward table and Shiganshina as a more consistent alternative. Choose the highest difficulty you can clear consistently rather than chasing a tier with repeated failures.

### Account safety

Roblox's Community Standards prohibit using or sharing exploits to gain an unfair advantage. Roblox Support also warns that modified apps or software that changes Roblox can lead to temporary suspension or permanent bans. No script author's "safe", "secure", or "undetected" claim should be treated as a guarantee.

The **Apply Manual / Account-Safe Defaults** button turns off the hub's external automation placeholders, ESP and movement alterations. It does not change any game data.

### Sources consulted

- Roblox Community Standards: https://about.roblox.com/community-standards
- Roblox Anti-cheat Messages: https://en.help.roblox.com/hc/en-us/articles/24275616578708-Anti-cheat-Messages
- AOTR perk reference: https://attackontitanrevolution.org/perks/
- AOTR skill-tree reference: https://attackontitanrevolution.org/skills/
- AOTR missions and progression guide: https://www.attack-on-titan-revolution.wiki/
- Public script listing and uploader claims (not treated as proof of safety): https://scriptblox.com/game/13379208636-attack-on-titan-revolution

