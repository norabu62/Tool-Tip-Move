[README.md](https://github.com/user-attachments/files/35993635/README.md)
# TooltipMove

A tiny World of Warcraft **1.12** addon (Turtle WoW / OctoWoW) that lets you move the default tooltip.

## Install

Copy the **`TooltipMove`** folder into `<WoW>\Interface\AddOns\` (or point your git addon manager at this repo; the addon lives in the `TooltipMove` subfolder).

## Use

Type **`/ttm`** in chat.

| Command | What it does |
|---|---|
| `/ttm unlock` | Shows a green drag handle and a sample tooltip. Drag the handle where you want the tooltip. |
| `/ttm lock` | Locks the position and hides the handle. |
| `/ttm toggle` | Switches between locked / unlocked. |
| `/ttm anchor <point>` | Chooses which point of the tooltip is pinned to the handle (see below). |
| `/ttm on` / `/ttm off` | Use your position / use Blizzard's default. |
| `/ttm reset` | Restore default settings. |
| `/ttm status` | Show current settings. |

`/tooltipmove` works as a longer alias. The addon always starts locked after login.

### Anchor point / grow direction

The tooltip point you choose is pinned to the same point of the handle, so the tooltip **grows away from that point**:

| Point | Tooltip grows |
|---|---|
| `BOTTOMRIGHT` (default) | up and to the left |
| `BOTTOMLEFT` | up and to the right |
| `TOPRIGHT` | down and to the left |
| `TOPLEFT` | down and to the right |
| `TOP` / `BOTTOM` | down / up, centered horizontally |
| `LEFT` / `RIGHT` | right / left, centered vertically |
| `CENTER` | outward in every direction |

While unlocked, run `/ttm anchor <point>` and the sample tooltip updates immediately.

## Notes

- Affects tooltips that use the default screen anchor (mouseover units, world objects, action buttons, etc.). Tooltips that attach to a frame (bags, spellbook, ...) are unchanged.
- Settings are saved per account in `TooltipMoveDB`.
