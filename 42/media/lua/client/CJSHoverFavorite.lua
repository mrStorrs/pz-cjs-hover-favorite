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
        "Toggle Favorite on Hovered Item or Stack",
        Keyboard.KEY_E,
        "Marks or unmarks every inventory item represented by the row under the mouse."
    )
end

Mod.options = options
Mod.keyOption = keyOption

local function getItemsFromRow(row)
    if not row then
        return nil
    end

    if instanceof(row, "InventoryItem") then
        return { row }
    end

    if type(row) ~= "table" or type(row.items) ~= "table" then
        return nil
    end

    local items = {}
    local contains = {}
    for _, item in ipairs(row.items) do
        if instanceof(item, "InventoryItem") and not contains[item] then
            table.insert(items, item)
            contains[item] = true
        end
    end

    return #items > 0 and items or nil
end

function Mod.getHoveredItemsFromPane(pane)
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

    return getItemsFromRow(pane.items[rowIndex])
end

function Mod.getHoveredItems()
    for playerNum = 0, getNumActivePlayers() - 1 do
        local playerData = getPlayerData(playerNum)
        if playerData then
            local playerPane = playerData.playerInventory and playerData.playerInventory.inventoryPane
            local items = Mod.getHoveredItemsFromPane(playerPane)
            if items then
                return items
            end

            local lootPane = playerData.lootInventory and playerData.lootInventory.inventoryPane
            items = Mod.getHoveredItemsFromPane(lootPane)
            if items then
                return items
            end
        end
    end

    return nil
end

function Mod.onKeyPressed(key)
    if key ~= Mod.keyOption:getValue() then
        return
    end

    local items = Mod.getHoveredItems()
    if items then
        local favorite = not items[1]:isFavorite()
        for _, item in ipairs(items) do
            item:setFavorite(favorite, true)
        end
    end
end

Events.OnKeyPressed.Add(Mod.onKeyPressed)
