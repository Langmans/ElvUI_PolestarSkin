--@debug@
-- Tests that run in the game, through WoWUnit (an addon of its own: install it to run them). They
-- check what the busted specs' test client only assumes: ElvUI's media, toolkit and installer,
-- Polestar's Skin API and settings, and the settings and shadow makers of Eltruism and WindTools where they are loaded. The
-- packager drops what is between the debug markers. tests/ingame_spec.lua runs the same tests on
-- the test client.

local NAME, ns = ... ---@type string, ElvUIPolestarSkinNamespace
local Unit = WoWUnit
if not Unit then return end

local E = ElvUI[1]
local AreEqual, IsTrue = Unit.AreEqual, Unit.IsTrue
local Tests = Unit(NAME, "PLAYER_LOGIN")

---@param value function|table|string|number|boolean|nil
---@return boolean
local function isFunction(value)
    return type(value) == "function"
end

---@param value table|string|number|boolean|nil
---@return boolean
local function isColor(value)
    return type(value) == "table"
        and type(value.r) == "number"
        and type(value.g) == "number"
        and type(value.b) == "number"
end

function Tests:ElvUIMediaHasTheColoursUsed()
    local m = E.media
    for _, key in ipairs({ "backdropcolor", "backdropfadecolor", "bordercolor", "rgbvaluecolor" }) do
        IsTrue(isColor(m[key]))
    end
end

function Tests:ElvUIGivesEveryFrameSetTemplateAndCreateShadow()
    local f = CreateFrame("Frame", nil, UIParent)
    f:Hide()
    IsTrue(isFunction(f.SetTemplate))
    IsTrue(isFunction(f.CreateShadow))
    IsTrue(isFunction(f.HookScript))
end

function Tests:SharedMediaHasElvUIsGeneralFont()
    AreEqual("string", type(E.Libs.LSM:Fetch("font", E.db.general.font)))
end

function Tests:PolestarHasTheSkinApiUsed()
    if not Polestar then return end
    local Theme = Polestar.Theme
    IsTrue(Theme.API_VERSION >= 2)
    IsTrue(isFunction(Theme.RegisterSkin))
    IsTrue(isFunction(Theme.SkinInfo))
    IsTrue(isFunction(Theme.Refresh))
    IsTrue(isFunction(Theme.GroundAlpha))
    IsTrue(isFunction(Theme.SkinKit.store))
    IsTrue(isFunction(Theme.SkinKit.bare))
end

function Tests:PolestarHasItsSettingsByPath()
    if not Polestar then return end
    IsTrue(isFunction(Polestar.Get))
    IsTrue(isFunction(Polestar.Set))
    local skin = Polestar.Get("ui.skin") --[[@as string?]]
    IsTrue(skin == nil or type(skin) == "string")
end

function Tests:ElvUIHasThePluginInstaller()
    local PI = E:GetModule("PluginInstaller") --[[@as ElvUIPluginInstaller]]
    IsTrue(isFunction(PI.Queue))
    IsTrue(isFunction(PI.CloseInstall))
    local f = _G.PluginInstallFrame --[[@as ElvUIPluginInstallFrame?]]
    if not f then return end
    IsTrue(f.SubTitle ~= nil and f.Desc1 ~= nil and f.Option1 ~= nil and f.Option2 ~= nil)
end

function Tests:ElvUIHasTheSkinsAndTexturesForAutoRoute()
    local S = E:GetModule("Skins") --[[@as ElvUISkins]]
    IsTrue(isFunction(S.HandleButton) and isFunction(S.HandleCheckBox))
    IsTrue(isFunction(S.HandleSliderFrame) and isFunction(S.HandleScrollBar))
    IsTrue(isFunction(S.HandleStatusBar))
    AreEqual("string", type(E.Media.Textures.PlusButton))
    AreEqual("string", type(E.Media.Textures.MinusButton))
end

function Tests:PolestarAutoRouteHasTheFramesSkinned()
    if not C_AddOns.IsAddOnLoaded("PolestarAutoRoute") then return end
    local button = _G.PolestarAutoRouteButton --[[@as {Left: table?, Right: table?}?]]
    IsTrue(button ~= nil and button.Left ~= nil and button.Right ~= nil)
    IsTrue(_G.PolestarAutoRouteOptions ~= nil)
    IsTrue(_G.PolestarAutoRouteOptionsScrollScrollBar ~= nil)
    local JP = Polestar.UI and Polestar.UI.JourneyPanel
    IsTrue(JP ~= nil and isFunction(JP.Refresh))
end

function Tests:PolestarKnowsTheSkin()
    if not Polestar then return end
    IsTrue(ns.Polestar.registered)
    IsTrue(Polestar.Theme.SkinInfo(ns.Polestar.ID) ~= nil)
end

function Tests:EltruismHasTheShadowSettingsUsed()
    local eltruism = _G.ElvUI_EltreumUI
    if not eltruism then return end
    ---@type EltruismShadowSettings
    local shadow = E.db.ElvUI_EltreumUI.skins.shadow
    AreEqual("boolean", type(shadow.enable))
    AreEqual("number", type(shadow.length))
    IsTrue(isFunction(eltruism.ShadowColor))
end

function Tests:WindToolsHasTheShadowSettingsUsed()
    local windTools = _G.WindTools
    if not windTools then return end
    ---@type WindToolsSkinSettings
    local skins = E.private.WT.skins
    AreEqual("boolean", type(skins.enable))
    AreEqual("boolean", type(skins.shadow))
    IsTrue(isFunction(windTools[1].Modules.Skins.CreateShadow))
end
--@end-debug@
