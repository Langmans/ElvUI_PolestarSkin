-- The ElvUI skin, registered through Polestar's Skin API (Theme.RegisterSkin, API 2). Polestar
-- paints its own look first (the painters' `base`), then each painter takes Polestar's fills,
-- borders and shadow off and puts ElvUI's template on a backdrop frame under the frame, kept in
-- the paint kit's store so Polestar hides it when another skin takes over. Polestar's hover washes,
-- glyphs and tab lines stay. The colours and the font come from a resolver, which Polestar asks
-- every time it builds its palette, so they follow ElvUI's media.

local NAME, ns = ... ---@type string, ElvUIPolestarSkinNamespace
local E = ElvUI[1]
local L = LibStub("AceLocale-3.0"):GetLocale(NAME)
-- Eltruism's or WindTools' shadow round the windows, as the player has it on there.
local look = LibStub("LibElvLook-1.0") --[[@as LibElvLook]]

local Skin = {}
ns.Polestar = Skin

-- The skin's id in Polestar, which Polestar saves as the player's choice.
Skin.ID = NAME
-- The Skin API version the skin is written against.
local API = 2

-- ElvUI's template for each kind of frame Polestar paints: windows and the parts inside them on
-- the transparent backdrop, controls on the default one. A window marked as the guide window or a
-- toast takes the window's painter, as Polestar falls back to it.
local templates = {
    window = "Transparent",
    panel = "Transparent",
    sidebar = "Transparent",
    inset = "Transparent",
    tile = "Transparent",
    button = "Default",
    dropdown = "Default",
    editbox = "Default",
    checkbox = "Default",
    tab = "Default",
}
-- The controls whose border lights in the value colour under the pointer, as ElvUI's buttons do.
local lightOnHover = { button = true, dropdown = true, tab = true, checkbox = true }

-- Each painted frame's backdrop, where the hover hooks find it. Weak keys.
---@type table<table, Frame>
local backdrops = setmetatable({}, { __mode = "k" })
-- The frames whose OnEnter and OnLeave are hooked already. Weak keys.
local hovered = setmetatable({}, { __mode = "k" })

---Colours a backdrop's border: the value colour when lit, else ElvUI's border colour.
---@param backdrop table
---@param lit boolean
local function border(backdrop, lit)
    local c = lit and E.media.rgbvaluecolor or E.media.bordercolor
    backdrop:SetBackdropBorderColor(c.r, c.g, c.b, 1)
end

---Whether a frame's state keeps its border lit: a focused field, a selected tab in the outline style.
---@param frame table
---@return boolean
local function lit(frame)
    return frame.psFocused == true or (frame.psSelected == true and ns.db().tabStyle == ns.tabStyles.outline)
end

---Lights the border under the pointer while the skin's backdrop shows (another skin hid it).
---@param frame table
local function onEnter(frame)
    local backdrop = backdrops[frame]
    if backdrop:IsShown() then border(backdrop, true) end
end

---@param frame table
local function onLeave(frame)
    local backdrop = backdrops[frame]
    if backdrop:IsShown() then border(backdrop, lit(frame)) end
end

---The backdrop frame under a painted frame: made the first time and kept in the kit's store.
---@param frame table
---@param kit PolestarSkinKit
---@return Frame
local function backdropOf(frame, kit)
    local own = kit.store(frame)
    local backdrop = own.backdrop ---@type Frame?
    if not backdrop then
        backdrop = CreateFrame("Frame", nil, frame)
        backdrop:SetAllPoints(frame)
        backdrop:EnableMouse(false)
        own.backdrop = backdrop
        backdrops[frame] = backdrop
    end
    return backdrop
end

---A painter for a kind of frame: Polestar's look, its fills and borders off, ElvUI's template under.
---@alias ElvUIPolestarSkinPainter fun(frame: table, base: fun(frame: table), kit: PolestarSkinKit)

---@param kind string
---@param template string
---@return ElvUIPolestarSkinPainter
local function painter(kind, template)
    local window = kind == "window"
    ---@param frame table
    ---@param base fun(frame: table)
    ---@param kit PolestarSkinKit
    local function paintFrame(frame, base, kit)
        base(frame)
        kit.bare(frame)
        local backdrop = backdropOf(frame, kit)
        -- A bare frame (Polestar's transparent guide window) shows no backdrop or shadow.
        if frame.psBare then
            look:SetShadow(backdrop, false)
            backdrop:Hide()
            return
        end
        backdrop:SetFrameLevel(math.max(0, frame:GetFrameLevel() - 1))
        -- Windows at Polestar's own opacity, as its house look has them.
        backdrop.customBackdropAlpha = window and (frame.psBgAlpha or Polestar.Theme.GroundAlpha()) or nil
        backdrop:SetTemplate(template)
        border(backdrop, lit(frame))
        backdrop:Show()
        -- A real false: nil would count as wanted.
        look:SetShadow(backdrop, window and ns.db().shadow)
        if lightOnHover[kind] and not hovered[frame] then
            hovered[frame] = true
            frame:HookScript("OnEnter", onEnter)
            frame:HookScript("OnLeave", onLeave)
        end
    end
    return paintFrame
end

---@type table<string, ElvUIPolestarSkinPainter>
local paint = {}
for kind, template in pairs(templates) do
    paint[kind] = painter(kind, template)
end
local paintTabBox = paint.tab
-- The tab styles in which Polestar's accent bar does not mark the selected tab.
local noBar = { [ns.tabStyles.gloss] = true, [ns.tabStyles.text] = true }

---A tab on ElvUI's gloss texture, the selected one filled with the value colour at the faded
---backdrop's alpha, as Eltruism colours ElvUI's own (Ace3) tabs.
---@param frame table
---@param backdrop Frame
local function gloss(frame, backdrop)
    backdrop:SetTemplate("Default", true)
    border(backdrop, false)
    if not frame.psSelected then return end
    local c = E.media.rgbvaluecolor
    backdrop:SetBackdropColor(c.r, c.g, c.b, E.media.backdropfadecolor.a)
end

---A tab in the chosen style: Polestar's accent bar marks the selected one except in the gloss and
---text styles; the plain style has no box.
---@param frame table
---@param base fun(frame: table)
---@param kit PolestarSkinKit
paint.tab = function(frame, base, kit)
    paintTabBox(frame, base, kit)
    local style = ns.db().tabStyle
    -- Polestar's accent bar (House.lua's tab painter), a texture on the tab.
    local skin = frame.psSkin ---@type {bar: Texture?}?
    local bar = skin and skin.bar
    if bar and noBar[style] then bar:Hide() end
    local backdrop = backdrops[frame]
    if style == ns.tabStyles.gloss then gloss(frame, backdrop) end
    if style == ns.tabStyles.plain then backdrop:Hide() end
end
---The close button: Polestar's glyph without its fill, as ElvUI's close buttons have no backdrop.
---@param frame table
---@param base fun(frame: table)
---@param kit PolestarSkinKit
paint.close = function(frame, base, kit)
    base(frame)
    kit.bare(frame)
end

-- The resolver's answer, filled again on every ask.
local tokens = {}
local font = {}

---The skin's colours and font as ElvUI has them now: its faded backdrop colour for the window
---ground, its backdrop colour for the panels, its border colour, its value colour as the accent,
---and its general font unless the font switch is off.
---@return table<string, ElvUIColor> tokens, {regular: string}? font
local function resolve()
    local m = E.media
    tokens.bg = m.backdropfadecolor
    tokens.panel, tokens.panelAlt, tokens.sidebar, tokens.footer =
        m.backdropcolor, m.backdropcolor, m.backdropcolor, m.backdropcolor
    tokens.border, tokens.windowBorder = m.bordercolor, m.bordercolor
    tokens.accent = m.rgbvaluecolor
    if not ns.db().font then return tokens, nil end
    font.regular = E.Libs.LSM:Fetch("font", E.db.general.font)
    return tokens, font
end

---Registers the skin with Polestar, when its Skin API is new enough. A refusal is reported as an
---error, so it shows in the error frame or BugSack.
function Skin.Register()
    local Theme = Polestar.Theme
    local version = Theme.API_VERSION or 0
    if version < API then
        ns.Log("skin", tostring(version), "Polestar's Skin API is too old")
        return
    end
    local ok, message = Theme.RegisterSkin(Skin.ID, {
        api = API,
        name = L.SKIN_NAME,
        addon = NAME,
        author = "Langmans",
        desc = L.SKIN_DESC,
        base = "polestar",
        shadow = false,
        paint = paint,
        resolve = resolve,
    })
    if ok then
        ns.Log("skin", "registered with Polestar, Skin API " .. version)
    else
        ns.Log("skin", tostring(message), "refused")
        geterrorhandler()(NAME .. ": Polestar refused the skin: " .. tostring(message))
    end
    Skin.registered = ok
end

---Has Polestar paint again, once the skin is registered.
function Skin.Refresh()
    if Skin.registered then Polestar.Theme.Refresh() end
end

---Whether the skin is the one picked in Polestar's settings (ui.skin).
---@return boolean
function Skin.InUse()
    return Skin.registered == true and Polestar.Get("ui.skin") == Skin.ID
end

---Picks the skin in Polestar's settings, as Polestar's own look cards do: Polestar paints with it
---at once, no reload needed.
function Skin.Use()
    Polestar.Set("ui.skin", Skin.ID)
end
