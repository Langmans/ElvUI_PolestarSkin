-- The plugin's ElvUI module. Its settings live in ElvUI's profile under the folder name
-- (E.db[NAME]), whether its installer ran in ElvUI's private settings (E.private[NAME]). The skin itself is Polestar.lua, registered once ElvUI's Skins sees Polestar
-- loaded; Polestar paints with it from then on, and is told to paint again when ElvUI's media or a
-- setting change.

local NAME, ns = ... ---@type string, ElvUIPolestarSkinNamespace
local E, V, P = ElvUI[1], ElvUI[3], ElvUI[4]

ns.NAME = NAME
-- How Polestar's tabs mark the selected one: filled with the value colour on ElvUI's gloss
-- texture (as Eltruism has ElvUI's own tabs), its accent bar, a value-colour outline, only its
-- brighter text, or the bar without an ElvUI box.
ns.tabStyles = { gloss = "gloss", bar = "bar", outline = "outline", text = "text", plain = "plain" }

P[NAME] = {
    shadow = true,
    font = true,
    tabStyle = ns.tabStyles.gloss,
    autoRoute = true,
}
V[NAME] = { installed = false }

local M = E:NewModule(NAME, "AceHook-3.0")

---The plugin's settings in the current profile.
---@return ElvUIPolestarSkinSettings
function ns.db()
    return E.db[NAME] --[[@as ElvUIPolestarSkinSettings]]
end

---Has Polestar paint every frame again with the current settings and ElvUI's media.
function ns.Update()
    ns.Polestar.Refresh()
end

---After ElvUI read its media again. With a media type it is SharedMedia announcing a new font or
---texture, which changes nothing of ElvUI's own.
---@param _ table E
---@param mediaType string?
function M:MediaChanged(_, mediaType)
    if not mediaType then ns.Update() end
end

function M:Initialize()
    LibStub("LibElvUIPlugin-1.0"):RegisterPlugin(NAME, ns.InsertOptions)
    self:SecureHook(E, "UpdateMedia", "MediaChanged")
    -- A moment after login, as ElvUI queues its plugins' installers.
    if not ns.Install.Done() then E:Delay(1, ns.Install.Queue) end
end

-- ElvUI's Skins calls this during its own start for an addon already loaded, before any plugin's
-- module, so it is set up as the files load.
local S = E:GetModule("Skins") ---@type ElvUISkins
S:AddCallbackForAddon("Polestar", NAME, function()
    ns.Polestar.Register()
end)
S:AddCallbackForAddon("PolestarAutoRoute", NAME .. "_PolestarAutoRoute", function()
    ns.AutoRoute.Skin()
end)

E:RegisterModule(M:GetName())
