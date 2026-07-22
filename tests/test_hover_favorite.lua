package.preload["PZAPI/ModOptions"] = function()
    return true
end

Keyboard = { KEY_E = 18 }

local registeredHandler = nil
Events = {
    OnKeyPressed = {
        Add = function(handler)
            registeredHandler = handler
        end,
        Remove = function()
        end,
    },
}

local createdOption = nil
local options = { dict = {} }

function options:getOption(id)
    return self.dict[id]
end

function options:addKeyBind(id, name, key, tooltip)
    local option = {
        id = id,
        name = name,
        key = key,
        tooltip = tooltip,
        getValue = function(self)
            return self.key
        end,
    }
    self.dict[id] = option
    createdOption = option
    return option
end

PZAPI = {
    ModOptions = {
        getOptions = function()
            return nil
        end,
        create = function()
            return options
        end,
    },
}

function instanceof(value, className)
    return className == "InventoryItem" and type(value) == "table" and value.isInventoryItem == true
end

local contextMenuVisible = false
function getPlayerContextMenu()
    return {
        isAnyVisible = function()
            return contextMenuVisible
        end,
    }
end

local activePlayerData = {}

function getNumActivePlayers()
    return 1
end

function getPlayerData(playerNum)
    return activePlayerData[playerNum]
end

local function newItem(favorite)
    local item = {
        isInventoryItem = true,
        favorite = favorite,
        favoriteSetCount = 0,
        transmitted = nil,
    }

    function item:isFavorite()
        return self.favorite
    end

    function item:setFavorite(value, transmit)
        self.favorite = value
        self.favoriteSetCount = self.favoriteSetCount + 1
        self.transmitted = transmit
    end

    return item
end

local function newPane(row)
    local pane = {
        items = { row },
        mouseOverOption = 1,
        player = 0,
        visible = true,
        mouseOver = true,
        overScrollBar = false,
    }

    function pane:isReallyVisible()
        return self.visible
    end

    function pane:isMouseOver()
        return self.mouseOver
    end

    function pane:isMouseOverScrollBar()
        return self.overScrollBar
    end

    return pane
end

local function setPanes(playerPane, lootPane)
    activePlayerData[0] = {
        playerInventory = { inventoryPane = playerPane },
        lootInventory = { inventoryPane = lootPane },
    }
end

assert(loadfile("42/media/lua/client/CJSHoverFavorite.lua"))()

assert(createdOption, "the key option should be registered")
assert(createdOption.key == Keyboard.KEY_E, "the default key should be E")
assert(registeredHandler == CJSHoverFavorite.onKeyPressed, "the key handler should be registered")

local item = newItem(false)
local pane = newPane(item)
setPanes(pane, nil)

registeredHandler(99)
assert(item.favorite == false, "an unrelated key should do nothing")

registeredHandler(Keyboard.KEY_E)
assert(item.favorite == true, "the configured key should favorite the hovered item")
assert(item.transmitted == true, "the favorite change should use vanilla synchronization")

registeredHandler(Keyboard.KEY_E)
assert(item.favorite == false, "pressing the configured key again should unfavorite the item")

createdOption.key = 33
registeredHandler(Keyboard.KEY_E)
assert(item.favorite == false, "the old key should stop working after a rebind")
registeredHandler(33)
assert(item.favorite == true, "the newly configured key should take effect without a reload")
createdOption.key = Keyboard.KEY_E
item.favorite = false

local firstStackItem = newItem(false)
local secondStackItem = newItem(false)
pane.items[1] = { items = { firstStackItem, firstStackItem, secondStackItem } }
registeredHandler(Keyboard.KEY_E)
assert(firstStackItem.favorite == true, "a stack header should favorite its first concrete item")
assert(secondStackItem.favorite == true, "a stack header should favorite every represented item")
assert(firstStackItem.favoriteSetCount == 1, "a duplicated stack representative should only be updated once")
assert(secondStackItem.transmitted == true, "every stack favorite change should use vanilla synchronization")

firstStackItem.favorite = true
secondStackItem.favorite = false
registeredHandler(Keyboard.KEY_E)
assert(firstStackItem.favorite == false, "a favorited stack representative should select unfavorite")
assert(secondStackItem.favorite == false, "unfavoriting a stack header should normalize the whole stack")

pane.items[1] = { items = { "separator" } }
registeredHandler(Keyboard.KEY_E)

pane.items[1] = item
pane.mouseOverOption = 0
registeredHandler(Keyboard.KEY_E)
assert(item.favorite == false, "a stale or invalid row should do nothing")

pane.mouseOverOption = 1
pane.dragging = 1
registeredHandler(Keyboard.KEY_E)
assert(item.favorite == false, "dragging should suppress the hotkey")

pane.dragging = nil
pane.overScrollBar = true
registeredHandler(Keyboard.KEY_E)
assert(item.favorite == false, "hovering the scrollbar should suppress the hotkey")

pane.overScrollBar = false
contextMenuVisible = true
registeredHandler(Keyboard.KEY_E)
assert(item.favorite == false, "an open context menu should suppress the hotkey")

contextMenuVisible = false
pane.visible = false
registeredHandler(Keyboard.KEY_E)
assert(item.favorite == false, "a hidden pane should suppress the hotkey")

pane.visible = true
pane.mouseOver = false
local lootItem = newItem(false)
setPanes(pane, newPane(lootItem))
registeredHandler(Keyboard.KEY_E)
assert(lootItem.favorite == true, "the hovered loot pane should also be supported")

print("test_hover_favorite.lua: all assertions passed")
