-- The plugin's page in ElvUI's options (/ec > Polestar Skin): every option read and written by its
-- own key in the profile, and Polestar told to paint again at once.

local NAME, ns = ... ---@type string, ElvUIPolestarSkinNamespace
local E = ElvUI[1]
local L = LibStub("AceLocale-3.0"):GetLocale(NAME)

---@param info string[]
---@return boolean|string
local function get(info)
    return ns.db()[info[#info]] --[[@as boolean|string]]
end

---@param info string[]
---@param value boolean|string
local function set(info, value)
    ns.db()[info[#info]] = value
    ns.Update()
end

---The shadow switch does something only with Eltruism or WindTools loaded.
---@return boolean
local function noShadow()
    return not LibStub("LibElvLook-1.0"):HasShadowAddon()
end

---The buttons need Polestar to have taken the skin.
---@return boolean
local function noSkin()
    return not ns.Polestar.registered
end

---The skin button is greyed out while ElvUI is Polestar's skin already.
---@return boolean
local function inUse()
    return ns.Polestar.InUse() or noSkin()
end

local function installAgain()
    ns.Install.Queue(true)
end

---Adds the page; LibElvUIPlugin calls it once ElvUI_Options is loaded.
function ns.InsertOptions()
    local ACH = E.Libs.ACH
    local page = ACH:Group(L.TITLE, nil, 50, nil, get, set)
    page.args.desc = ACH:Description(L.DESC, 1)
    page.args.use = ACH:Execute(L.USE, L.USE_DESC, 2, ns.Polestar.Use, nil, nil, nil, nil, nil, inUse)
    page.args.install = ACH:Execute(L.INSTALL_AGAIN, nil, 3, installAgain, nil, nil, nil, nil, nil, noSkin)
    page.args.font = ACH:Toggle(L.font_TITLE, L.font_DESC, 4, nil, nil, "full")
    page.args.shadow = ACH:Toggle(L.shadow_TITLE, L.shadow_DESC, 5, nil, nil, "full", nil, nil, noShadow)
    local styles = {}
    for key in pairs(ns.tabStyles) do
        styles[key] = L["tabStyle_" .. key]
    end
    page.args.tabStyle = ACH:Select(L.tabStyle_TITLE, L.tabStyle_DESC, 6, styles)
    page.args.autoRoute = ACH:Toggle(L.autoRoute_TITLE, L.autoRoute_DESC, 7, nil, nil, "full")
    E.Options.args[NAME] = page
end
