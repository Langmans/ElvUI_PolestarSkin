-- A simulated client for the plugin. ElvUI: E with its media, profile, private settings and options,
-- SetTemplate and CreateShadow as Toolkit.lua has them, E:Delay, the Skins module's addon callbacks,
-- the PluginInstaller and its frame, LibElvUIPlugin, AceLocale, SharedMedia and
-- LibAceConfigHelper. Polestar: its Skin API as Theme/SkinApi.lua and Theme/Theme.lua offer it
-- (RegisterSkin, the paint kit, Refresh), with a painter run the way Theme.Skin runs one, and its
-- settings (Get, Set). Eltruism and WindTools: their shadow settings and
-- shadow makers. NewClient() resets the globals, loads the .toc's files, then logs in.

---@class TestClientOptions
---@field name string? the folder name the plugin is loaded under, default ElvUI_PolestarSkin
---@field polestar boolean? default true: Polestar is loaded
---@field polestarApi number? the Skin API version Polestar has, default 2
---@field polestarRefuses string? Polestar refuses the skin, with this reason
---@field noOptions boolean? ElvUI_Options not loaded
---@field db table? the plugin's settings in the profile, over its defaults
---@field eltruism boolean? Eltruism (ElvUI_EltreumUI) is loaded, with its shadows on (true) or off
---@field windtools boolean? ElvUI_WindTools is loaded, with its skins on (true) or off
---@field windtoolsShadow boolean? WindTools' own shadow option, default on
---@field elvuiFont string? ElvUI's general font in the profile (E.db.general.font)
---@field installed boolean? the plugin's installer already ran on this character
---@field elvuiInstalled boolean? default true: ElvUI's own installer is done
---@field polestarSkin string? the skin chosen in Polestar's settings (ui.skin), default none
---@field autoRoute boolean? PolestarAutoRoute is loaded, with its button and options panel built
---@field autoRouteBare boolean? with autoRoute: none of its frames is there (not what the plugin expects)

---@param t table
---@return table
local function copy(t)
    local c = {}
    for k, v in pairs(t) do
        c[k] = type(v) == "table" and copy(v) or v
    end
    return c
end

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    local name = opts.name or "ElvUI_PolestarSkin"
    local client = { modules = {}, ns = {}, NAME = name, refreshes = 0, errors = {}, delays = {} }
    -- The files the client knows by path, with their file IDs.
    client.fileIDs = {
        ["Interface\\Buttons\\UI-PlusButton-Up"] = 130838,
        ["Interface\\Buttons\\UI-MinusButton-Up"] = 130821,
    }

    -- The error handler (BugSack's, the error frame): records what it is handed.
    function geterrorhandler()
        return function(message)
            client.errors[#client.errors + 1] = message
        end
    end

    function hooksecurefunc(object, method, hook)
        local original = object[method]
        object[method] = function(...)
            local results = { original(...) }
            hook(...)
            return unpack(results)
        end
    end

    ---A frame as the client makes one, with the backdrop API on every frame (ElvUI's SetTemplate
    ---adds BackdropTemplate where it is missing) and the scripts a test can fire.
    ---@param kind string? the object type, default "Frame"
    ---@param parent table?
    ---@param frameName string? a global name, as CreateFrame's
    ---@return table
    local function Frame(kind, parent, frameName)
        local f =
            { kind = kind or "Frame", children = {}, scripts = {}, shown = true, parent = parent, name = frameName }
        if frameName then _G[frameName] = f end
        -- A child sits one level above its parent, as the client stacks them.
        f.level = parent and parent.level + 1 or 1
        if parent then parent.children[#parent.children + 1] = f end
        function f:GetObjectType()
            return self.kind
        end
        function f:GetParent()
            return self.parent
        end
        function f:GetName()
            return self.name
        end
        function f:GetChildren()
            return unpack(self.children)
        end
        ---A texture, which keeps its file as the client does: a path set is read back as its file ID.
        function f:CreateTexture()
            local t = {}
            function t:SetTexture(file)
                self.file = file
            end
            function t:GetTextureFileID()
                return client.fileIDs[self.file] or self.file
            end
            return t
        end
        function f:SetAllPoints(target)
            self.allPoints = target
        end
        function f:GetFrameLevel()
            return self.level
        end
        function f:SetFrameLevel(level)
            self.level = level
        end
        function f:EnableMouse(enable)
            self.mouse = enable
        end
        function f:Show()
            self.shown = true
        end
        function f:Hide()
            self.shown = false
        end
        ---Shown, as the client has it: this frame and every parent shown.
        function f:IsShown()
            return self.shown
        end
        function f:SetScript(script, fn)
            self.scripts[script] = fn
        end
        function f:HookScript(script, fn)
            local old = self.scripts[script]
            self.scripts[script] = function(...)
                if old then old(...) end
                fn(...)
            end
        end
        ---Runs a script as the client would on an event of the frame (OnEnter, OnLeave).
        function f:Fire(script)
            if self.scripts[script] then self.scripts[script](self) end
        end
        function f:SetBackdrop(backdrop)
            self.backdrop = backdrop
        end
        function f:SetBackdropColor(r, g, b, a)
            self.backdropColor = { r, g, b, a or 1 }
        end
        function f:SetBackdropBorderColor(r, g, b, a)
            self.borderColor = { r, g, b, a or 1 }
        end
        function f:SetTemplate(...)
            return client.E:SetTemplate(self, ...)
        end
        ---Toolkit.lua's CreateShadow: a shadow frame of the given size round the frame.
        function f:CreateShadow(size)
            self.shadow = Frame("Frame", self)
            self.shadow.length = size
        end
        return f
    end
    client.Frame = Frame
    function CreateFrame(kind, _, parent)
        return Frame(kind, parent)
    end
    UIParent = Frame("Frame")

    -- LibStub with the libraries the plugin asks for.
    local locales = {}
    local ACH = {}
    function ACH:Group(groupName, desc, order, childGroups, get, set)
        return {
            type = "group",
            name = groupName,
            desc = desc,
            order = order,
            childGroups = childGroups,
            get = get,
            set = set,
            args = {},
        }
    end
    function ACH:Toggle(toggleName, desc, order, _, _, width, get, set, disabled)
        return {
            type = "toggle",
            name = toggleName,
            desc = desc,
            order = order,
            width = width,
            get = get,
            set = set,
            disabled = disabled,
        }
    end
    function ACH:Select(selectName, desc, order, values, _, width, get, set, disabled)
        return {
            type = "select",
            name = selectName,
            desc = desc,
            order = order,
            values = values,
            width = width,
            get = get,
            set = set,
            disabled = disabled,
        }
    end
    function ACH:Execute(execName, desc, order, func, _, _, width, _, _, disabled)
        return {
            type = "execute",
            name = execName,
            desc = desc,
            order = order,
            func = func,
            width = width,
            disabled = disabled,
        }
    end
    function ACH:Description(descName, order)
        return { type = "description", name = descName, order = order }
    end
    -- SharedMedia: every font name is a file in its folder here.
    local LSM = {
        Fetch = function(_, _, fontName)
            return "Fonts\\SharedMedia\\" .. fontName .. ".ttf"
        end,
    }
    local libs = {
        ["AceLocale-3.0"] = {
            NewLocale = function(_, app, _, isDefault)
                if not isDefault then return nil end
                locales[app] = setmetatable({}, {
                    __newindex = function(t, k, v)
                        rawset(t, k, v == true and k or v)
                    end,
                })
                return locales[app]
            end,
            GetLocale = function(_, app)
                return locales[app]
            end,
        },
        ["LibElvUIPlugin-1.0"] = {
            RegisterPlugin = function(_, pluginName, callback)
                client.plugin = pluginName
                client.optionsCallback = callback
            end,
        },
    }
    -- Embedded libraries (LibElvLook-1.0) register themselves the way they do in game.
    LibStub = setmetatable({
        NewLibrary = function(_, major)
            if libs[major] then return nil end
            libs[major] = {}
            return libs[major]
        end,
    }, {
        __call = function(_, libName)
            return assert(libs[libName], "no library " .. libName)
        end,
    })

    -- ElvUI: the engine, its profile defaults (P), private defaults (V) and media.
    local E = { frames = {}, Libs = { ACH = ACH, LSM = LSM } }
    local P, V = { general = { font = "PT Sans Narrow", fontStyle = "OUTLINE" } }, { general = {} }
    E.media = {
        backdropcolor = { r = 0.1, g = 0.1, b = 0.1 },
        backdropfadecolor = { r = 0.06, g = 0.06, b = 0.06, a = 0.8 },
        bordercolor = { r = 0, g = 0, b = 0 },
        rgbvaluecolor = { r = 0.09, g = 0.52, b = 0.82 },
        blankTex = "Interface\\ElvUI\\Blank",
        -- The statusbar texture of ElvUI's Gloss Texture setting, which its Ace3 tabs are drawn on.
        glossTex = "Interface\\SharedMedia\\Gradient",
    }
    E.Options = not opts.noOptions and { args = {} } or nil
    client.E = E

    ---Toolkit.lua's SetTemplate: ElvUI's blank backdrop (its gloss texture with glossTex), its colours (the faded one for
    ---"Transparent", the frame's customBackdropAlpha over the alpha), the border colour, and the
    ---frame registered for ElvUI's colour updates.
    function E:SetTemplate(frame, template, glossTex)
        frame.template = template or "Default"
        local bgFile = glossTex and self.media.glossTex or self.media.blankTex
        frame:SetBackdrop({ edgeFile = self.media.blankTex, bgFile = bgFile, edgeSize = 1 })
        local c = template == "Transparent" and self.media.backdropfadecolor or self.media.backdropcolor
        local a = frame.customBackdropAlpha or (template == "Transparent" and c.a) or 1
        frame:SetBackdropColor(c.r, c.g, c.b, a)
        local b = self.media.bordercolor
        frame:SetBackdropBorderColor(b.r, b.g, b.b, 1)
        self.frames[frame] = true
    end
    ---Where ElvUI reads its media again (after a colour or font option, a new profile).
    function E:UpdateMedia(_) end

    ---E:Delay: the call is kept until client:RunDelays().
    function E:Delay(_, fn, ...)
        client.delays[#client.delays + 1] = { fn = fn, args = { ... } }
    end

    -- ElvUI's media paths (E.Media), next to its colours (E.media).
    E.Media =
        { Textures = { PlusButton = "Interface\\ElvUI\\PlusButton", MinusButton = "Interface\\ElvUI\\MinusButton" } }

    local S = { callbacks = {} }
    ---S:AddCallbackForAddon runs the function once ElvUI's skins are up and the addon is loaded.
    function S:AddCallbackForAddon(addonName, _, fn)
        self.callbacks[#self.callbacks + 1] = { addon = addonName, fn = fn }
    end
    -- Skins.lua's handlers: each marks the frame with what handled it, and counts.
    local handlers = { "HandleButton", "HandleCheckBox", "HandleSliderFrame", "HandleScrollBar", "HandleStatusBar" }
    for _, handler in ipairs(handlers) do
        S[handler] = function(_, frame, arg)
            frame.handled, frame.handledArg = handler, arg
            frame.handledTimes = (frame.handledTimes or 0) + 1
        end
    end
    -- The PluginInstaller: Queue keeps each install; the frame has its texts and option buttons.
    local PI = { queue = {} }
    function PI:Queue(install)
        self.queue[#self.queue + 1] = install
    end
    function PI:CloseInstall()
        self.closed = true
    end
    local installFrame = Frame("Frame", UIParent)
    for _, key in ipairs({ "SubTitle", "Desc1", "Desc2", "Desc3" }) do
        installFrame[key] = {
            SetText = function(self, value)
                self.text = value
            end,
        }
    end
    for i = 1, 4 do
        local option = Frame("Button", installFrame)
        option.shown = false
        function option:SetText(text)
            self.text = text
        end
        installFrame["Option" .. i] = option
    end
    _G.PluginInstallFrame = installFrame
    client.PI = PI
    function E:GetModule(moduleName)
        return ({ Skins = S, PluginInstaller = PI })[moduleName]
    end
    function E:NewModule(moduleName)
        local module = { name = moduleName }
        function module:GetName()
            return self.name
        end
        function module:SecureHook(object, method, handler)
            hooksecurefunc(object, method, function(...)
                self[handler](self, ...)
            end)
        end
        client.modules[moduleName] = module
        return module
    end
    function E:RegisterModule(moduleName)
        client.registered = moduleName
    end
    ElvUI = { E, {}, V, P, {} }

    -- Polestar's Skin API: RegisterSkin keeps the spec, Refresh counts the repaints.
    _G.Polestar = nil
    if opts.polestar ~= false then
        local Theme = { API_VERSION = opts.polestarApi or 2, skins = {} }
        function Theme.RegisterSkin(id, spec)
            if opts.polestarRefuses then return false, opts.polestarRefuses end
            Theme.skins[id] = spec
            return true
        end
        function Theme.SkinInfo(id)
            return Theme.skins[id]
        end
        function Theme.Refresh()
            client.refreshes = client.refreshes + 1
        end
        ---The window opacity of Polestar's settings (ui.bgOpacity).
        function Theme.GroundAlpha()
            return 0.9
        end
        -- The paint kit: store(f) a table per frame for the skin's own pieces, bare(f) Polestar's
        -- fills, borders and shadow off.
        Theme.SkinKit = {
            store = function(f)
                f.psStore = f.psStore or {}
                return f.psStore
            end,
            bare = function(f)
                f.bared = true
            end,
        }
        -- Polestar's settings by path (Core/Init.lua's ns.Get and ns.Set), ui.skin among them.
        local settings = { ["ui.skin"] = opts.polestarSkin }
        -- The Journey panel of the guide window (UI/JourneyPanel.lua): its frame, and Refresh.
        local JP = { frame = Frame("Frame", UIParent) }
        function JP.Refresh()
            client.journeyRefreshes = (client.journeyRefreshes or 0) + 1
        end
        client.JP = JP
        _G.Polestar = {
            UI = { JourneyPanel = JP },
            Theme = Theme,
            Get = function(path)
                return settings[path]
            end,
            Set = function(path, value)
                settings[path] = value
            end,
        }
        client.Theme, client.polestarSettings = Theme, settings
    end

    for _, file in ipairs(TOC_FILES) do
        assert(loadfile(file))(name, client.ns)
    end

    -- Login: ElvUI reads the profile and private settings, defaults included; its Skins module
    -- runs the addon callbacks of loaded addons, then the plugins' modules start.
    E.db = copy(P)
    E.private = copy(V)
    E.private.install_complete = opts.elvuiInstalled ~= false and "16.01" or nil
    E.private[name].installed = opts.installed or false
    for k, v in pairs(opts.db or {}) do
        E.db[name][k] = v
    end
    E.db.general.font = opts.elvuiFont or E.db.general.font
    -- WindTools: its private skin settings, and its Skins module's CreateShadow.
    _G.WindTools = nil
    if opts.windtools ~= nil then
        E.private.WT = { skins = { enable = opts.windtools, shadow = opts.windtoolsShadow ~= false } }
        local skins = {
            CreateShadow = function(_, frame)
                frame.shadow = Frame("Frame", frame)
                frame.shadow.wind = true
            end,
        }
        _G.WindTools = { { Modules = { Skins = skins } } }
    end
    -- Eltruism: its profile's shadow settings and ShadowColor, which colours a shadow its way.
    _G.ElvUI_EltreumUI = nil
    if opts.eltruism ~= nil then
        E.db.ElvUI_EltreumUI = { skins = { shadow = { enable = opts.eltruism, length = 4 } } }
        _G.ElvUI_EltreumUI = {
            ShadowColor = function(_, shadow)
                shadow.colored = true
            end,
        }
    end
    -- PolestarAutoRoute, as its ADDON_LOADED leaves it: the floating Recalculate button
    -- (UIPanelButtonTemplate: Left, Middle, Right) and its options panel, a scroll frame over cards
    -- (BackdropTemplate, with title, items and key) holding check boxes, buttons and the slider.
    _G.PolestarAutoRouteButton, _G.PolestarAutoRouteOptions, _G.PolestarAutoRouteOptionsScrollScrollBar = nil, nil, nil
    C_AddOns = {
        IsAddOnLoaded = function(addonName)
            return addonName == "PolestarAutoRoute" and opts.autoRoute == true
        end,
    }
    local function panelButton(parent, buttonName)
        local b = Frame("Button", parent, buttonName)
        b.Left, b.Middle, b.Right = {}, {}, {}
        return b
    end
    client.panelButton = panelButton
    if opts.autoRoute and not opts.autoRouteBare then
        local ar = {}
        ar.button = panelButton(UIParent, "PolestarAutoRouteButton")
        ar.panel = Frame("Frame", UIParent, "PolestarAutoRouteOptions")
        ar.panel.shown = false
        ar.scroll = Frame("ScrollFrame", ar.panel, "PolestarAutoRouteOptionsScroll")
        ar.scrollBar = Frame("Slider", ar.scroll, "PolestarAutoRouteOptionsScrollScrollBar")
        ar.scrollUp = Frame("Button", ar.scrollBar)
        ar.content = Frame("Frame", ar.scroll)
        ar.card = Frame("Frame", ar.content)
        ar.card.title, ar.card.items, ar.card.key = {}, {}, "settings"
        ar.check = Frame("CheckButton", ar.card)
        ar.cardButton = panelButton(ar.card)
        ar.slider = Frame("Slider", ar.card, "PolestarAutoRouteFarmSlider")
        ar.bar = Frame("StatusBar", ar.card)
        ar.row = Frame("Frame", ar.card)
        client.ar = ar
    end
    for _, cb in ipairs(S.callbacks) do
        if cb.addon == "Polestar" and opts.polestar ~= false then cb.fn() end
        if cb.addon == "PolestarAutoRoute" and opts.autoRoute then cb.fn() end
    end
    for _, module in pairs(client.modules) do
        module:Initialize()
    end

    ---The skin the plugin registered with Polestar, under its id.
    ---@return table?
    function client:Skin()
        return self.Theme and self.Theme.skins[self.ns.Polestar.ID]
    end
    ---A frame painted as Theme.Skin paints one of `kind` while the skin is in use: the skin's own
    ---painter for the kind (a window marked psGuide or psLight takes the guide's or the toast's
    ---when there is one), handed Polestar's own paint as `base`, which marks the frame.
    ---@param kind string
    ---@param frame table? a frame painted before, painted again; else a new one
    ---@return table
    function client:Paint(kind, frame)
        frame = frame or Frame("Frame", UIParent)
        local paint = self:Skin().paint
        local fn = paint[kind]
        if kind == "window" and frame.psGuide and paint.guide then fn = paint.guide end
        if kind == "window" and frame.psLight and paint.toast then fn = paint.toast end
        -- Polestar's own paint; a tab's is the accent bar at its foot, shown while it is selected
        -- (House.lua's tab painter, psSkin.bar).
        local function base(f)
            f.based = kind
            if kind ~= "tab" then return end
            f.psSkin = f.psSkin or {}
            local bar = f.psSkin.bar or Frame("Frame", f)
            f.psSkin.bar = bar
            bar.shown = f.psSelected == true
        end
        if fn then
            fn(frame, base, self.Theme.SkinKit)
        else
            base(frame)
        end
        return frame
    end
    ---The pieces the skin keeps on a frame hidden, as Polestar hides them when another skin
    ---paints the frame.
    ---@param frame table
    function client:SkinLeaves(frame)
        for _, piece in pairs(frame.psStore or {}) do
            piece:Hide()
        end
    end
    ---The skin's resolver, asked as Polestar asks it when it builds the palette.
    ---@return table tokens, table? font
    function client:Resolve()
        return self:Skin().resolve({ elvui = E })
    end
    ---Loads ElvUI_Options: LibElvUIPlugin runs the plugin's callback.
    function client:LoadOptions()
        self.optionsCallback()
        return E.Options.args[name]
    end
    ---An option on the plugin's page by its key.
    ---@param key string
    ---@return table
    function client:Option(key)
        return self:LoadOptions().args[key]
    end
    ---Changes a setting as its option on the page does.
    function client:Set(key, value)
        self:LoadOptions().set({ key }, value)
    end
    ---The plugin's settings in the profile.
    function client:Db()
        return E.db[name]
    end
    ---Runs the E:Delay calls made so far.
    function client:RunDelays()
        local delays = self.delays
        self.delays = {}
        for _, d in ipairs(delays) do
            d.fn(unpack(d.args))
        end
    end
    ---Shows page n of the install queued last, its option buttons cleared first.
    ---@param n integer
    ---@return table frame PluginInstallFrame
    function client:InstallPage(n)
        for i = 1, 4 do
            installFrame["Option" .. i].shown = false
            installFrame["Option" .. i].scripts.OnClick = nil
        end
        PI.queue[#PI.queue].Pages[n]()
        return installFrame
    end
    ---Clicks an option button of the installer page shown.
    ---@param i integer
    function client:Click(i)
        installFrame["Option" .. i]:Fire("OnClick")
    end
    ---Opens PolestarAutoRoute's options panel, as the Settings window shows it.
    function client:OpenAutoRouteOptions()
        self.ar.panel.shown = true
        self.ar.panel:Fire("OnShow")
    end
    ---PolestarAutoRoute's block in the Journey panel, as Journey.lua builds it at login: a frame
    ---under the panel's frame, its title line a frame with the fold icon (Blizzard's minus while
    ---unfolded) and the label; then the panel refreshed.
    ---@return table head the title line
    function client:AutoRouteBlock()
        local block = Frame("Frame", self.JP.frame)
        local head = Frame("Frame", block)
        head.Fold = head:CreateTexture()
        head.Fold:SetTexture("Interface\\Buttons\\UI-MinusButton-Up")
        head.Label = {}
        self.JP.Refresh()
        return head
    end
    return client
end
