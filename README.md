# CJS Hover Favorite

A small Project Zomboid Build 42 mod that toggles Favorite on the inventory item or stack under the mouse.

## Usage

Hover an item row in either inventory pane and press the configured key. The default is `E`. Change it under **Options → Mods → CJS Hover Favorite**.

On the top-level row of a stack, the key applies one shared Favorite state to every concrete item represented by that row, matching the vanilla context-menu action. The representative item's current state determines whether the whole stack is favorited or unfavorited. The hotkey does nothing over headers, scrollbars, invalid rows, hidden panes, or while dragging an item.

## Layout

- `42/media/lua/client/CJSHoverFavorite.lua` registers the mod option and handles the key press.
- `42/mod.info` contains the Build 42 metadata.
- `common/` is present for Build 42 mod discovery on case-sensitive systems.

## Local validation

From the repository root:

```sh
lua5.1 tests/test_hover_favorite.lua
```

An in-game check is still required to confirm the hotkey appears in Mod Options and toggles the visible favorite star in the active UI stack.
