-- PolestarAutoRoute's own frames, which Polestar's Skin API does not reach: its floating
-- Recalculate route button, the fold icon of its block in the guide window's Journey panel, and
-- its options panel. Each is found as PolestarAutoRoute builds it, and left alone when it is not
-- there or not what this expects. ElvUI's skins cannot be taken off again: the switch takes
-- effect at the next login or reload.

local _, ns = ... ---@type string, ElvUIPolestarSkinNamespace
local E = ElvUI[1]
local S = E:GetModule("Skins") ---@type ElvUISkins

local AutoRoute = {}
ns.AutoRoute = AutoRoute

-- Frames already handed to ElvUI's skins.
local skinned = setmetatable({}, { __mode = "k" })

-- Blizzard's plus and minus, by path (what PolestarAutoRoute sets) and by file ID (what the
-- client reads back), to ElvUI's.
local folds = {
    ["Interface\\Buttons\\UI-PlusButton-Up"] = "PlusButton",
    [130838] = "PlusButton",
    ["Interface\\Buttons\\UI-MinusButton-Up"] = "MinusButton",
    [130821] = "MinusButton",
}

---Puts ElvUI's plus or minus in place of Blizzard's on the fold icon.
---@param texture Texture
---@param file string|number?
local function foldFile(texture, file)
    local key = file and folds[file]
    if key then texture:SetTexture(E.Media.Textures[key]) end
end

---One piece of the options panel, by what it is: a check box, a slider, the progress bar (in
---ElvUI's value colour), a panel button (UIPanelButtonTemplate's Left and Right), or a card (a
---frame with title, items and key).
---@param frame Frame
local function skinPiece(frame)
    if skinned[frame] then return end
    local piece = frame --[[@as {Left: table?, Right: table?, title: table?, items: table?, key: string?}]]
    local kind = frame:GetObjectType()
    if kind == "CheckButton" then
        S:HandleCheckBox(frame)
    elseif kind == "Slider" then
        S:HandleSliderFrame(frame)
    elseif kind == "StatusBar" then
        local c = E.media.rgbvaluecolor
        S:HandleStatusBar(frame, { c.r, c.g, c.b })
    elseif kind == "Button" and piece.Left and piece.Right then
        S:HandleButton(frame)
    elseif piece.title and piece.items and piece.key then
        frame:SetTemplate("Transparent")
    else
        return
    end
    skinned[frame] = true
end

---Every frame given and everything under it.
---@param ... Frame
local function walk(...)
    for i = 1, select("#", ...) do
        local frame = select(i, ...) --[[@as Frame]]
        skinPiece(frame)
        walk(frame:GetChildren())
    end
end

---The options panel as it is shown: its scroll bar first (a slider, but not the farm slider),
---then its pieces, those made since the last show included.
---@param panel Frame
local function skinPanel(panel)
    local bar = _G.PolestarAutoRouteOptionsScrollScrollBar --[[@as Frame?]]
    if bar and not skinned[bar] then
        skinned[bar] = true
        S:HandleScrollBar(bar)
    end
    walk(panel:GetChildren())
end

---The fold icon among the frames given: a block's title line holds it, with the label.
---@param ... Frame
---@return Texture?
local function foldIn(...)
    for i = 1, select("#", ...) do
        local head = select(i, ...) --[[@as {Fold: Texture?, Label: table?}]]
        if head.Fold and head.Label then return head.Fold end
    end
end

---@param ... Frame the Journey panel's children: the block among them
---@return Texture?
local function findFold(...)
    for i = 1, select("#", ...) do
        local fold = foldIn((select(i, ...)):GetChildren())
        if fold then return fold end
    end
end

local foldFound = false

---Looks for the block under the Journey panel, until it is found once.
---@param JP {frame: Frame?}
local function hookFold(JP)
    if foldFound or not JP.frame then return end
    local fold = findFold(JP.frame:GetChildren())
    if not fold then return end
    foldFound = true
    ns.Log("autoroute", "fold icon")
    hooksecurefunc(fold, "SetTexture", foldFile)
    foldFile(fold, fold:GetTextureFileID())
end

---Skins what PolestarAutoRoute has built; ElvUI's Skins calls it once that addon is loaded.
function AutoRoute.Skin()
    if not ns.db().autoRoute then return end
    local button = _G.PolestarAutoRouteButton --[[@as Frame?]]
    ns.Log("autoroute", "button", not button and "not found" or nil)
    if button then S:HandleButton(button) end
    local panel = _G.PolestarAutoRouteOptions --[[@as Frame?]]
    ns.Log("autoroute", "options panel", not panel and "not found" or nil)
    if panel then panel:HookScript("OnShow", skinPanel) end
    -- The block is built at login, under the Journey panel, which refreshes whenever it changes.
    local polestar = _G.Polestar
    local JP = polestar and polestar.UI and polestar.UI.JourneyPanel
    if JP then
        hooksecurefunc(JP, "Refresh", function()
            hookFold(JP)
        end)
        hookFold(JP)
    end
end
