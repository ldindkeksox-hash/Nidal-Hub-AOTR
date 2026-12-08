# Nidal Hub — Attack on Titan Revolution

This is a separate AOTR project that reuses the Nidal Hub visual style. It does not modify the Blox Fruits repository.

## Current interface

- **Home** — shortcuts and hub overview
- **Missions** — Shiganshina Skirmish start/retry controls and Auto Hover Farm
- **Combat** — blade reload, grab escape, nape strike timing and speed; true multi-hit remains a preview
- **Visuals** — Titan / Nape ESP layout (not connected in this build)
- **Movement** — movement options preview
- **Raids** — raid options preview; not supported by the current farm module
- **Loadout** — Families, Perks, Artifacts, Memories and equipment guide
- **Guides** — ODM perks, mission progression and account-safety notes
- **Stats** — player and session display
- **Misc** — utility options preview
- **Settings** — Nidal themes, transparency, mini-dashboard, config and named profiles

## Auto Hover Farm — current scope

The initial gameplay module is deliberately narrow:

- **Supported activity:** Shiganshina, Skirmish and blade equipment. Solo play is recommended; multiplayer behavior has not been verified.
- Detects living titans in the mission and selects the nearest available target.
- Approaches the titan's nape from an elevated rear/side angle, requests the game's own client blade input, then retreats to a high position.
- Changes approach angle after a miss and respects a configurable minimum interval between swings.
- Can request mission creation/start from the lobby and request retry from the reward screen.
- Can reload spare blade sets, refill at a nearby station when enabled, retreat when health is low, and attempt the game's grab escape action.
- Default tuning: 140 studs retreat height, 400 approach speed, 0.70 s minimum hit interval, rest threshold at 30% health, one blade segment kept in reserve.

**Not implemented:** true multi-target / multi-hit attacks, raids, waves, spear farming, other maps, mission modifiers, automatic cutscenes/chest claims, continuous guaranteed flight immunity, or verified automatic re-execution after a server teleport.

The farm needs an executor exposing `getactors()` and `run_on_actor()` so it can request the game's own client-side blade input. If those functions are missing, the toggle should refuse to start and show an error. This script has received static source checks only; it has **not** been run in a live Roblox session. No claim is made that the farm is undetectable, risk-free, or guaranteed to prevent all titan hits.

## Settings and persistence

The Nidal theme, floating menu toggle, G keybind, mini-dashboard, local config and named profile manager are retained. The recommended preset sets true Multi Hit to off because this initial farm attacks one titan at a time.

## UI dependency

The script loads the existing WindUI backend from:

`https://raw.githubusercontent.com/ldindkeksox-hash/UI/main/ui.lua`

## Research notes and sources

Public AOTR menu listings advertise combinations of Auto Farm, nape targeting, auto retry, auto reload/refill, grab escape, hover/fly and mission controls. Those are uploader descriptions, not independent proof that every listed feature works or is safe:

- [Recent Auto Farm listing (Nov 2026)](https://robloxscripts.com/script/attack-on-titan-revolution-insta-kill-auto-farm-auto-prestige-and-more)
- [Recent AOTR farm feature listing (Dec 2026)](https://robloxscripts.com/script/auto-farm-instant-refill-auto-wave-auto-quest-onehub)
- [Lunar Hub feature listing](https://scriptblox.com/script/Attack-on-Titan-Revolution-Lunar-Hub-or-Kill-From-Above-Nape-ESP-Auto-Mission-MORE-233894)
- [Official Attack on Titan Revolution game listing](https://www.roblox.com/games/13379208636/Attack-on-Titan-Revolution)

Roblox states that exploits and modified applications/software that change how Roblox works can lead to temporary suspension or permanent bans. Never rely on third-party "undetected" claims:

- [Roblox Anti-cheat Messages](https://en.help.roblox.com/hc/en-us/articles/24275616578708-Anti-cheat-Messages)
- [Roblox Community Standards](https://about.roblox.com/community-standards)
