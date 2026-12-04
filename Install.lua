-- The first-run installer, in ElvUI's PluginInstaller: a welcome page, a page to make ElvUI the
-- skin in Polestar or keep Polestar's, and an end page. It is done when its end page or its skip
-- button is clicked, or when ElvUI is already the skin in Polestar; until then it comes back at
-- each login. It waits for ElvUI's own installer, and for Polestar to have taken the skin.

local NAME, ns = ... ---@type string, ElvUIPolestarSkinNamespace
local E = ElvUI[1]
local L = LibStub("AceLocale-3.0"):GetLocale(NAME)
local PI = E:GetModule("PluginInstaller") ---@type ElvUIPluginInstaller

local Install = {}
ns.Install = Install

---@return boolean
function Install.Done()
    return E.private[NAME].installed == true
end

---Marks the installer as run on this character.
function Install.Finish()
    E.private[NAME].installed = true
end

---Clears the installer frame's texts, then sets the page's title and text.
---@param title string
---@param desc string
---@param desc2 string?
---@return ElvUIPluginInstallFrame
local function page(title, desc, desc2)
    local f = _G.PluginInstallFrame --[[@as ElvUIPluginInstallFrame]]
    f.SubTitle:SetText(title)
    f.Desc1:SetText(desc)
    f.Desc2:SetText(desc2 or "")
    f.Desc3:SetText("")
    return f
end

---Shows an option button with its text and what a click does.
---@param button Button
---@param text string
---@param onClick function
local function option(button, text, onClick)
    button:Show()
    button:SetText(text)
    button:SetScript("OnClick", onClick)
end

local function done()
    Install.Finish()
    PI:CloseInstall()
end

local function welcome()
    local f = page(L.WELCOME, L.WELCOME_DESC, L.WELCOME_SKIP)
    option(f.Option1, L.SKIP, done)
end

local function skin()
    local f = page(L.USE_TITLE, L.USE_PAGE)
    option(f.Option1, L.USE, ns.Polestar.Use)
    option(f.Option2, L.KEEP, function() end)
end

local function finished()
    local f = page(L.FINISHED, L.FINISHED_DESC)
    option(f.Option1, L.FINISH, done)
end

local pages = { welcome, skin, finished }
local titles = { L.WELCOME, L.USE_TITLE, L.FINISHED }

---Queues the installer. Without `again`, only when it never ran, ElvUI's own installer is done and
---Polestar took the skin; with ElvUI already Polestar's skin it then counts as run instead.
---@param again boolean?
function Install.Queue(again)
    if not again then
        if Install.Done() or not E.private.install_complete or not ns.Polestar.registered then return end
        if ns.Polestar.InUse() then
            Install.Finish()
            return
        end
    end
    PI:Queue({ Title = L.INSTALL_TITLE, Name = NAME, Pages = pages, StepTitles = titles })
end
