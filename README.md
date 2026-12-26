# EZAssist

Standalone Return of Reckoning addon: one managed hotbar macro `/assist <player>`.

**Friendly lock** (on by default): press the macro while targeting an ally to lock them; target yourself and press to clear. The lock also clears when that ally leaves your party or warband. Turn the mode off with the config checkbox or `/eza lock off`. **Auto KD**: with no lock, scenarios / party / warband pick by KillDamage -> Deathblows -> Total Damage.

Extracted from [CustomUI](https://github.com/Talladego/CustomUIv3) SmartAssist. Do **not** run both at once.

## Features

- Friendly lock + Auto KD fallback (scenarios / party / warband via scoreboard / `GRP_STATS`)
- Range filter, sticky pick, optional clear while you have a living hostile player
- Always-active icon (`23166`). Order gold glow for manual lock, Destruction green for Auto KD (brighter for a new target). No glow checkbox; `/eza glow` still turns the glow on or off
- Config: `/ezassist`, `/ezass`, `/eza`, or click the yellow/orange **[EZAssist]** System chat tag
- Bind and press the macro yourself (RoR ignores `/assist` from addon Lua)

## Install

1. Copy into `Interface\AddOns\EZAssist\` (or `.\tools\deploy.ps1` from this repo)
2. Enable **EZAssist** (optional: **LibSlash** for slash commands)
3. `/reload`

## Slash (LibSlash)

| Command | Effect |
| :--- | :--- |
| `/ezassist` `/ezass` `/eza` | Open config |
| `/eza help` | Help |
| `/eza on` / `off` | Enable / disable |
| `/eza range <1-500>` | Assist range (ft) |
| `/eza clearhostile on\|off` | Clear macro while hostile targeted |
| `/eza glow on\|off` | Glow while the macro has a target |
| `/eza notify on\|off` | Chat when pick changes |
| `/eza lock on\|off` | Lock the selected ally when the macro is pressed |
| `/eza status` | Diagnostics |

Settings (`EZAssist.Settings`): `enabled`, `clearOnHostile`, `glowOnNewAssist`, `preferFriendlyTarget`, `range`, `notify`.

## Deploy

```powershell
.\tools\deploy.ps1
```

See [CHANGELOG.md](CHANGELOG.md).
