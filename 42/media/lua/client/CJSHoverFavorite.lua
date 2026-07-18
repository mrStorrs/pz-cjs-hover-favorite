require "PZAPI/ModOptions"

local MOD_ID = "cjsHoverFavorite"
local KEY_OPTION_ID = "toggleFavoriteKey"

local previousKeyHandler = CJSHoverFavorite and CJSHoverFavorite.onKeyPressed
if previousKeyHandler then
    Events.OnKeyPressed.Remove(previousKeyHandler)
end

CJSHoverFavorite = CJSHoverFavorite or {}
local Mod = CJSHoverFavorite

local options = PZAPI.ModOptions:getOptions(MOD_ID)
if not options then
    options = PZAPI.ModOptions:create(MOD_ID, "CJS Hover Favorite")
end

local keyOption = options:getOption(KEY_OPTION_ID)
if not keyOption then
    keyOption = options:addKeyBind(
        KEY_OPTION_ID,
        "Toggle Favorite on Hovered Item",
        Keyboard.KEY_E,
        "Marks or unmarks the inventory item currently under the mouse."
    )
end

Mod.options = options
Mod.keyOption = keyOption

local function getItemFromRow(row)
    if not row then
        return nil
    end

    if instanceof(row, "InventoryItem") then
        return row
    end

    if type(row) ~= "table" or type(row.items) ~= "table" then
        return nil
    end

    local item = row.items[1]
    if item and instanceof(item, "InventoryItem") then
        return item
    end

    return nil
end

function Mod.getHoveredItemFromPane(pane)
    if not pane or not pane.items or not pane:isReallyVisible() or not pane:isMouseOver() then
        return nil
    end

    if pane:isMouseOverScrollBar() or pane.dragging or pane.draggingMarquis then
        return nil
    end

    if getPlayerContextMenu(pane.player):isAnyVisible() then
        return nil
    end

    local rowIndex = pane.mouseOverOption
    if type(rowIndex) ~= "number" or rowIndex <= 0 then
        return nil
    end

    return getItemFromRow(pane.items[rowIndex])
end

function Mod.getHoveredItem()
    for playerNum = 0, getNumActivePlayers() - 1 do
        local playerData = getPlayerData(playerNum)
        if playerData then
            local playerPane = playerData.playerInventory and playerData.playerInventory.inventoryPane
            local item = Mod.getHoveredItemFromPane(playerPane)
            if item then
                return item
            end

            local lootPane = playerData.lootInventory and playerData.lootInventory.inventoryPane
            item = Mod.getHoveredItemFromPane(lootPane)
            if item then
                return item
            end
        end
    end

    return nil
end

function Mod.onKeyPressed(key)
    if key ~= Mod.keyOption:getValue() then
        return
    end

    local item = Mod.getHoveredItem()
    if item then
        item:setFavorite(not item:isFavorite(), true)
    end
end

Events.OnKeyPressed.Add(Mod.onKeyPressed)
