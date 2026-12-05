-- The plugin on the test client (tests/wow.lua): the skin it registers with Polestar, its
-- painters and resolver, the shadows of Eltruism and WindTools, and its options page.

---@param c ElvUIColor
---@return number[]
local function rgba(c, a)
    return { c.r, c.g, c.b, a or c.a or 1 }
end

describe("the plugin", function()
    it("takes every name the game sees from its folder", function()
        local client = NewClient({ name = "Tester" })
        assert.are.equal("Tester", client.plugin)
        assert.are.equal("Tester", client.registered)
        assert.is_table(client.Theme.skins.Tester)
        assert.is_table(client.E.db.Tester)
        assert.is_table(client:LoadOptions())
    end)

    it("starts without Polestar and registers nothing", function()
        local client = NewClient({ polestar = false })
        assert.is_nil(client.ns.Polestar.registered)
        client.E:UpdateMedia()
    end)

    it("leaves a Polestar alone whose Skin API is older than 2", function()
        local client = NewClient({ polestarApi = 1 })
        assert.is_nil(client:Skin())
        client.E:UpdateMedia()
        assert.are.equal(0, client.refreshes)
    end)

    it("reports it as an error when Polestar refuses the skin, and asks no repaint after", function()
        local client = NewClient({ polestarRefuses = "unknown token" })
        assert.are.same({ "ElvUI_PolestarSkin: Polestar refused the skin: unknown token" }, client.errors)
        client.E:UpdateMedia()
        assert.are.equal(0, client.refreshes)
    end)
end)

describe("the skin", function()
    it("is registered with Polestar as ElvUI, on Polestar's own look, without Polestar's shadow", function()
        local client = NewClient()
        local skin = client:Skin()
        assert.are.equal(2, skin.api)
        assert.are.equal("ElvUI", skin.name)
        assert.are.equal("ElvUI_PolestarSkin", skin.addon)
        assert.are.equal("polestar", skin.base)
        assert.is_false(skin.shadow)
        assert.is_string(skin.desc)
    end)

    it("takes its colours from ElvUI's media, as they are when Polestar asks", function()
        local client = NewClient()
        local m = client.E.media
        m.rgbvaluecolor = { r = 1, g = 0.5, b = 0 }
        local tokens = client:Resolve()
        assert.are.equal(m.backdropfadecolor, tokens.bg)
        for _, key in ipairs({ "panel", "panelAlt", "sidebar", "footer" }) do
            assert.are.equal(m.backdropcolor, tokens[key])
        end
        assert.are.equal(m.bordercolor, tokens.border)
        assert.are.equal(m.bordercolor, tokens.windowBorder)
        assert.are.equal(m.rgbvaluecolor, tokens.accent)
    end)

    it("takes ElvUI's general font, or Polestar's own with the font switch off", function()
        local client = NewClient({ elvuiFont = "Roboto" })
        local _, font = client:Resolve()
        assert.are.same({ regular = "Fonts\\SharedMedia\\Roboto.ttf" }, font)
        client:Set("font", false)
        _, font = client:Resolve()
        assert.is_nil(font)
    end)

    it("has Polestar paint again when ElvUI's media change, not when SharedMedia adds a file", function()
        local client = NewClient()
        client.E:UpdateMedia("font")
        assert.are.equal(0, client.refreshes)
        client.E:UpdateMedia()
        assert.are.equal(1, client.refreshes)
    end)
end)

describe("the painters", function()
    it("put a window on ElvUI's transparent backdrop at Polestar's opacity, under the window", function()
        local client = NewClient()
        local window = client:Paint("window")
        assert.are.equal("window", window.based)
        assert.is_true(window.bared)
        local backdrop = window.psStore.backdrop
        assert.are.equal(window, backdrop:GetParent())
        assert.are.equal(window, backdrop.allPoints)
        assert.are.equal("Transparent", backdrop.template)
        assert.are.same(rgba(client.E.media.backdropfadecolor, 0.9), backdrop.backdropColor)
        assert.are.equal(window:GetFrameLevel() - 1, backdrop:GetFrameLevel())
        assert.is_false(backdrop.mouse)
        assert.is_true(backdrop:IsShown())
    end)

    it("keep a window's own opacity and never go under level 0", function()
        local client = NewClient()
        local window = client.Frame("Frame", UIParent)
        window.psBgAlpha, window.level = 1, 0
        client:Paint("window", window)
        local backdrop = window.psStore.backdrop
        assert.are.equal(1, backdrop.backdropColor[4])
        assert.are.equal(0, backdrop:GetFrameLevel())
    end)

    it("give the guide window and the toasts the window's look", function()
        local client = NewClient()
        for _, mark in ipairs({ "psGuide", "psLight" }) do
            local frame = client.Frame("Frame", UIParent)
            frame[mark] = true
            client:Paint("window", frame)
            assert.are.equal("Transparent", frame.psStore.backdrop.template)
        end
    end)

    it("leave a bare window without a backdrop", function()
        local client = NewClient()
        local window = client:Paint("window")
        window.psBare = true
        client:Paint("window", window)
        assert.is_false(window.psStore.backdrop:IsShown())
    end)

    it("paint a frame again on the backdrop it had, shown again after another skin hid it", function()
        local client = NewClient()
        local panel = client:Paint("panel")
        local backdrop = panel.psStore.backdrop
        client:SkinLeaves(panel)
        client:Paint("panel", panel)
        assert.are.equal(backdrop, panel.psStore.backdrop)
        assert.are.equal(1, #panel.children)
        assert.is_true(backdrop:IsShown())
    end)

    it("put the parts inside a window on the transparent backdrop and the controls on the default one", function()
        local client = NewClient()
        for _, kind in ipairs({ "panel", "sidebar", "inset", "tile" }) do
            assert.are.equal("Transparent", client:Paint(kind).psStore.backdrop.template, kind)
        end
        for _, kind in ipairs({ "button", "dropdown", "editbox", "checkbox", "tab" }) do
            assert.are.equal("Default", client:Paint(kind).psStore.backdrop.template, kind)
        end
    end)

    it("leave the close button's glyph alone, without a backdrop", function()
        local client = NewClient()
        local close = client:Paint("close")
        assert.are.equal("close", close.based)
        assert.is_true(close.bared)
        assert.is_nil(close.psStore)
    end)

    it("leave Polestar's own paint on the kinds the skin does not take", function()
        local client = NewClient()
        assert.is_nil(client:Skin().paint.scrollbar)
    end)

    it("light a control's border in ElvUI's value colour under the pointer", function()
        local client = NewClient()
        local m = client.E.media
        local button = client:Paint("button")
        local backdrop = button.psStore.backdrop
        button:Fire("OnEnter")
        assert.are.same(rgba(m.rgbvaluecolor), backdrop.borderColor)
        button:Fire("OnLeave")
        assert.are.same(rgba(m.bordercolor), backdrop.borderColor)
        -- Painted again, the hover is hooked once.
        client:Paint("button", button)
        button:Fire("OnEnter")
        assert.are.same(rgba(m.rgbvaluecolor), backdrop.borderColor)
    end)

    it("leave the border alone under the pointer once another skin took the frame", function()
        local client = NewClient()
        local button = client:Paint("button")
        local backdrop = button.psStore.backdrop
        client:SkinLeaves(button)
        button:Fire("OnEnter")
        assert.are.same(rgba(client.E.media.bordercolor), backdrop.borderColor)
    end)

    it("keep a focused field in the value colour, the pointer gone", function()
        local client = NewClient()
        local field = client.Frame("EditBox", UIParent)
        field.psFocused = true
        client:Paint("editbox", field)
        field:Fire("OnEnter")
        field:Fire("OnLeave")
        assert.are.same(rgba(client.E.media.rgbvaluecolor), field.psStore.backdrop.borderColor)
    end)
end)

describe("the tab styles", function()
    ---A selected and a resting tab painted in a style.
    ---@param style string?
    local function tabs(style)
        local client = NewClient({ db = style and { tabStyle = style } or nil })
        local selected = client.Frame("Button", UIParent)
        selected.psSelected = true
        client:Paint("tab", selected)
        return client, selected, client:Paint("tab")
    end

    it("fill the selected tab with the value colour on ElvUI's gloss texture by default", function()
        local client, selected, resting = tabs()
        local m = client.E.media
        assert.are.equal("gloss", client:Db().tabStyle)
        for _, tab in ipairs({ selected, resting }) do
            assert.are.equal(m.glossTex, tab.psStore.backdrop.backdrop.bgFile)
            assert.are.same(rgba(m.bordercolor), tab.psStore.backdrop.borderColor)
            assert.is_false(tab.psSkin.bar:IsShown())
        end
        -- As Eltruism has ElvUI's own tabs: the value colour at the faded backdrop's alpha.
        assert.are.same(rgba(m.rgbvaluecolor, m.backdropfadecolor.a), selected.psStore.backdrop.backdropColor)
        assert.are.same(rgba(m.backdropcolor), resting.psStore.backdrop.backdropColor)
        selected:Fire("OnEnter")
        assert.are.same(rgba(m.rgbvaluecolor), selected.psStore.backdrop.borderColor)
    end)

    it("keep the plain backdrop on the other tab styles", function()
        local client = tabs("bar")
        local _, selected = tabs("outline")
        assert.are.equal(client.E.media.blankTex, selected.psStore.backdrop.backdrop.bgFile)
    end)

    it("mark the selected tab by Polestar's bar in the bar style, every border in ElvUI's colour", function()
        local client, selected, resting = tabs("bar")
        local border = rgba(client.E.media.bordercolor)
        assert.are.same(border, selected.psStore.backdrop.borderColor)
        assert.is_true(selected.psSkin.bar:IsShown())
        assert.is_false(resting.psSkin.bar:IsShown())
        -- Under the pointer it lights, and goes back to the border colour after.
        selected:Fire("OnEnter")
        assert.are.same(rgba(client.E.media.rgbvaluecolor), selected.psStore.backdrop.borderColor)
        selected:Fire("OnLeave")
        assert.are.same(border, selected.psStore.backdrop.borderColor)
    end)

    it("outline the selected tab in the value colour in the outline style", function()
        local client, selected, resting = tabs("outline")
        local value = rgba(client.E.media.rgbvaluecolor)
        selected:Fire("OnEnter")
        selected:Fire("OnLeave")
        assert.are.same(value, selected.psStore.backdrop.borderColor)
        assert.are.same(rgba(client.E.media.bordercolor), resting.psStore.backdrop.borderColor)
    end)

    it("leave only the text to mark the selected tab in ElvUI's text style", function()
        local client, selected = tabs("text")
        assert.are.same(rgba(client.E.media.bordercolor), selected.psStore.backdrop.borderColor)
        assert.is_false(selected.psSkin.bar:IsShown())
        assert.is_true(selected.psStore.backdrop:IsShown())
    end)

    it("draw no box in the plain style, Polestar's bar kept, no light under the pointer", function()
        local client, selected = tabs("plain")
        local backdrop = selected.psStore.backdrop
        assert.is_false(backdrop:IsShown())
        assert.is_true(selected.psSkin.bar:IsShown())
        selected:Fire("OnEnter")
        assert.are.same(rgba(client.E.media.bordercolor), backdrop.borderColor)
    end)

    it("change at the next paint after the option, with a box again when it leaves plain", function()
        local client, selected = tabs("plain")
        client:Set("tabStyle", "outline")
        assert.are.equal(1, client.refreshes)
        client:Paint("tab", selected)
        assert.is_true(selected.psStore.backdrop:IsShown())
        assert.are.same(rgba(client.E.media.rgbvaluecolor), selected.psStore.backdrop.borderColor)
    end)

    it("are offered on the options page, each with a name", function()
        local values = NewClient():Option("tabStyle").values
        for _, style in ipairs({ "gloss", "bar", "outline", "text", "plain" }) do
            assert.is_string(values[style], style)
        end
    end)
end)

describe("the shadows", function()
    it("are Eltruism's round the windows, at its length and in its colour, while its shadows are on", function()
        local client = NewClient({ eltruism = true })
        local backdrop = client:Paint("window").psStore.backdrop
        assert.are.equal(4, backdrop.shadow.length)
        assert.is_true(backdrop.shadow.colored)
        assert.is_true(backdrop.shadow:IsShown())
    end)

    it("are WindTools' with its skins and its shadows on", function()
        local client = NewClient({ windtools = true })
        local backdrop = client:Paint("window").psStore.backdrop
        assert.is_true(backdrop.shadow.wind)
    end)

    it("are none while Eltruism's and WindTools' own shadows are off", function()
        for _, opts in ipairs({
            { eltruism = false },
            { windtools = false },
            { windtools = true, windtoolsShadow = false },
            {},
        }) do
            local client = NewClient(opts)
            assert.is_nil(client:Paint("window").psStore.backdrop.shadow)
        end
    end)

    it("go round windows only, not the parts and controls inside them", function()
        local client = NewClient({ eltruism = true })
        assert.is_nil(client:Paint("panel").psStore.backdrop.shadow)
        assert.is_nil(client:Paint("button").psStore.backdrop.shadow)
    end)

    it("follow the plugin's switch at the next paint, and a bare window has none", function()
        local client = NewClient({ eltruism = true })
        local window = client:Paint("window")
        local shadow = window.psStore.backdrop.shadow
        client:Set("shadow", false)
        client:Paint("window", window)
        assert.is_false(shadow:IsShown())
        client:Set("shadow", true)
        client:Paint("window", window)
        assert.is_true(shadow:IsShown())
        window.psBare = true
        client:Paint("window", window)
        assert.is_false(shadow:IsShown())
    end)
end)

describe("the installer", function()
    it("is queued once, a moment after login, on a character that never ran it", function()
        local client = NewClient()
        assert.are.equal(0, #client.PI.queue)
        client:RunDelays()
        assert.are.equal(1, #client.PI.queue)
        local install = client.PI.queue[1]
        assert.are.equal("ElvUI_PolestarSkin", install.Name)
        assert.are.equal(3, #install.Pages)
        assert.are.equal(3, #install.StepTitles)
    end)

    it("is not queued once it ran, before ElvUI's own, or without the skin in Polestar", function()
        for _, opts in ipairs({
            { installed = true },
            { elvuiInstalled = false },
            { polestar = false },
            { polestarRefuses = "no" },
        }) do
            local client = NewClient(opts)
            client:RunDelays()
            assert.are.equal(0, #client.PI.queue)
        end
    end)

    it("counts as run, unqueued, when ElvUI is the skin in Polestar already", function()
        local client = NewClient({ polestarSkin = "ElvUI_PolestarSkin" })
        client:RunDelays()
        assert.are.equal(0, #client.PI.queue)
        assert.is_true(client.E.private.ElvUI_PolestarSkin.installed)
    end)

    it("makes ElvUI the skin in Polestar, or keeps Polestar's", function()
        local client = NewClient({ polestarSkin = "vellum" })
        client:RunDelays()
        local frame = client:InstallPage(2)
        assert.is_true(frame.Option1.shown and frame.Option2.shown)
        assert.is_string(frame.SubTitle.text)
        client:Click(2)
        assert.are.equal("vellum", client.polestarSettings["ui.skin"])
        client:Click(1)
        assert.are.equal("ElvUI_PolestarSkin", client.polestarSettings["ui.skin"])
    end)

    it("can be skipped on its first page", function()
        local client = NewClient()
        client:RunDelays()
        local frame = client:InstallPage(1)
        assert.is_true(frame.Option1.shown)
        client:Click(1)
        assert.is_true(client.E.private.ElvUI_PolestarSkin.installed)
        assert.is_true(client.PI.closed)
    end)

    it("is done on its last page, without a reload", function()
        local client = NewClient()
        client:RunDelays()
        client:InstallPage(3)
        client:Click(1)
        assert.is_true(client.E.private.ElvUI_PolestarSkin.installed)
        assert.is_true(client.PI.closed)
    end)
end)

describe("PolestarAutoRoute", function()
    it("gets ElvUI's button skin on its Recalculate route button", function()
        local client = NewClient({ autoRoute = true })
        assert.are.equal("HandleButton", client.ar.button.handled)
    end)

    it("gets ElvUI's skins in its options panel once shown, each frame once", function()
        local client = NewClient({ autoRoute = true })
        local ar = client.ar
        assert.is_nil(ar.check.handled)
        client:OpenAutoRouteOptions()
        assert.are.equal("Transparent", ar.card.template)
        assert.are.equal("HandleCheckBox", ar.check.handled)
        assert.are.equal("HandleButton", ar.cardButton.handled)
        assert.are.equal("HandleSliderFrame", ar.slider.handled)
        assert.are.equal("HandleScrollBar", ar.scrollBar.handled)
        -- The progress bar while the route is worked out: in ElvUI's value colour.
        assert.are.equal("HandleStatusBar", ar.bar.handled)
        local c = client.E.media.rgbvaluecolor
        assert.are.same({ c.r, c.g, c.b }, ar.bar.handledArg)
        -- The scroll bar's arrows, the rows and the content are not the panel's buttons or cards.
        assert.is_nil(ar.scrollUp.handled)
        assert.is_nil(ar.row.template)
        assert.is_nil(ar.content.template)
        client:OpenAutoRouteOptions()
        assert.are.equal(1, ar.check.handledTimes)
        assert.are.equal(1, ar.scrollBar.handledTimes)
    end)

    it("skins a check box its panel made since, at the next show", function()
        local client = NewClient({ autoRoute = true })
        client:OpenAutoRouteOptions()
        local later = client.Frame("CheckButton", client.ar.row)
        client:OpenAutoRouteOptions()
        assert.are.equal("HandleCheckBox", later.handled)
    end)

    it("draws the fold icon of its block with ElvUI's plus and minus, once the block is there", function()
        local client = NewClient({ autoRoute = true })
        client.JP.Refresh()
        local head = client:AutoRouteBlock()
        assert.are.equal("Interface\\ElvUI\\MinusButton", head.Fold.file)
        head.Fold:SetTexture("Interface\\Buttons\\UI-PlusButton-Up")
        assert.are.equal("Interface\\ElvUI\\PlusButton", head.Fold.file)
        head.Fold:SetTexture("Interface\\Buttons\\UI-MinusButton-Up")
        assert.are.equal("Interface\\ElvUI\\MinusButton", head.Fold.file)
        client.JP.Refresh()
        assert.are.equal("Interface\\ElvUI\\MinusButton", head.Fold.file)
    end)

    it("leaves a fold icon alone that shows another file", function()
        local client = NewClient({ autoRoute = true })
        local head = client:AutoRouteBlock()
        head.Fold:SetTexture("Interface\\Other")
        assert.are.equal("Interface\\Other", head.Fold.file)
    end)

    it("is left alone with its switch off", function()
        local client = NewClient({ autoRoute = true, db = { autoRoute = false } })
        client:OpenAutoRouteOptions()
        local head = client:AutoRouteBlock()
        assert.is_nil(client.ar.button.handled)
        assert.is_nil(client.ar.check.handled)
        assert.are.equal("Interface\\Buttons\\UI-MinusButton-Up", head.Fold.file)
    end)

    it("leaves out what is not there, without an error", function()
        local client = NewClient({ autoRoute = true, autoRouteBare = true })
        assert.are.same({}, client.errors)
        NewClient({ autoRoute = true, polestar = false })
    end)

    it("has its switch on the options page, on by default", function()
        local client = NewClient()
        assert.is_true(client:Db().autoRoute)
        assert.are.equal("toggle", client:Option("autoRoute").type)
    end)
end)

describe("the options page", function()
    it("makes ElvUI the skin in Polestar from its button, greyed out once it is", function()
        local client = NewClient({ polestarSkin = "vellum" })
        local use = client:Option("use")
        assert.are.equal("execute", use.type)
        assert.is_false(use.disabled())
        use.func()
        assert.are.equal("ElvUI_PolestarSkin", client.polestarSettings["ui.skin"])
        assert.is_true(use.disabled())
    end)

    it("runs the installer again from its button, also once it ran", function()
        local client = NewClient({ installed = true })
        local install = client:Option("install")
        assert.is_false(install.disabled())
        install.func()
        assert.are.equal(1, #client.PI.queue)
    end)

    it("greys both buttons out without the skin in Polestar", function()
        for _, opts in ipairs({ { polestar = false }, { polestarRefuses = "no" } }) do
            local client = NewClient(opts)
            assert.is_true(client:Option("use").disabled())
            assert.is_true(client:Option("install").disabled())
        end
    end)

    it("is left out without ElvUI_Options", function()
        local client = NewClient({ noOptions = true })
        assert.is_nil(client.E.Options)
    end)

    it("reads and writes the settings by key, and has Polestar paint again", function()
        local client = NewClient()
        local page = client:LoadOptions()
        assert.is_true(page.get({ "shadow" }))
        client:Set("shadow", false)
        assert.is_false(client:Db().shadow)
        assert.are.equal(1, client.refreshes)
        assert.is_string(page.args.desc.name)
    end)

    it("greys the shadow switch out without Eltruism or WindTools", function()
        assert.is_true(NewClient():Option("shadow").disabled())
        assert.is_false(NewClient({ windtools = false }):Option("shadow").disabled())
        assert.is_false(NewClient({ eltruism = false }):Option("shadow").disabled())
    end)

    it("works without Polestar", function()
        local client = NewClient({ polestar = false })
        client:Set("font", false)
        assert.is_false(client:Db().font)
    end)
end)
