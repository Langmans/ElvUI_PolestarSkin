---@meta
-- Editor-only types: the parts of ElvUI, Polestar, Eltruism and WindTools the plugin touches, as
-- their own code defines them (ElvUI's General\Core.lua, Toolkit.lua and Skins.lua; Polestar's
-- Theme\Theme.lua and Theme\SkinApi.lua), and the plugin's own tables. Not in the .toc, not in
-- releases.

---ElvUI's global: { E, L, V, P, G }; the plugin uses the engine and the profile defaults.
---@class ElvUIGlobal
---@field [1] ElvUIEngine
---@field [3] table<string, table> private defaults (V)
---@field [4] {general: {font: string, fontStyle: string}, [string]: table} profile defaults (P)

---@type ElvUIGlobal
ElvUI = nil

---An ElvUI colour: a table with r, g, b and sometimes a.
---@class ElvUIColor
---@field r number
---@field g number
---@field b number
---@field a? number

---@class ElvUIMedia
---@field backdropcolor ElvUIColor
---@field backdropfadecolor ElvUIColor
---@field bordercolor ElvUIColor
---@field rgbvaluecolor ElvUIColor

---@class ElvUIEngine
---@field media ElvUIMedia
---@field Media {Textures: {PlusButton: string, MinusButton: string}} ElvUI's media paths
---@field db table<string, any>|{general: {font: string, fontStyle: string}} the profile; the plugin's settings under its folder name
---@field public private table<string, any> the private settings
---@field Libs {ACH: LibAceConfigHelper, LSM: LibSharedMedia}
---@field Options {args: table<string, table>}
---@field NewModule fun(self: ElvUIEngine, name: string, ...: string): ElvUIPolestarSkinModule
---@field RegisterModule fun(self: ElvUIEngine, name: string)
---@field GetModule fun(self: ElvUIEngine, name: string): any
---@field UpdateMedia fun(self: ElvUIEngine, mediaType: string?)
---@field Delay fun(self: ElvUIEngine, delay: number, func: function, ...: any)

---ElvUI's PluginInstaller (General\PluginInstaller.lua).
---@class ElvUIPluginInstaller
---@field Queue fun(self: ElvUIPluginInstaller, install: {Title: string, Name: string, Pages: function[], StepTitles: string[]})
---@field CloseInstall fun(self: ElvUIPluginInstaller)

---ElvUI's PluginInstaller frame: a title, three lines of text and four option buttons.
---@class ElvUIPluginInstallFrame : Frame
---@field SubTitle FontString
---@field Desc1 FontString
---@field Desc2 FontString
---@field Desc3 FontString
---@field Option1 Button
---@field Option2 Button
---@field Option3 Button
---@field Option4 Button

---@class ElvUIPolestarSkinModule
---@field GetName fun(self: ElvUIPolestarSkinModule): string
---@field SecureHook fun(self: ElvUIPolestarSkinModule, object: table, method: string, handler: string)

---ElvUI's Skins module (Skins.lua): what the plugin uses of it.
---@class ElvUISkins
---@field AddCallbackForAddon fun(self: ElvUISkins, addonName: string, name: string, func: fun())
---@field HandleButton fun(self: ElvUISkins, button: Frame)
---@field HandleCheckBox fun(self: ElvUISkins, checkbox: Frame)
---@field HandleSliderFrame fun(self: ElvUISkins, slider: Frame)
---@field HandleScrollBar fun(self: ElvUISkins, scrollBar: Frame)
---@field HandleStatusBar fun(self: ElvUISkins, statusBar: Frame, color: number[]?, template: string?)

---@class LibElvUIPlugin
---@field RegisterPlugin fun(self: LibElvUIPlugin, name: string, callback: fun())

---ElvUI's LibAceConfigHelper: the option builders the page uses.
---@class LibAceConfigHelper
---@field Group fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, childGroups: string?, get: function?, set: function?, disabled: function?): {args: table<string, table>}
---@field Select fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, values: table<string, string>, confirm: boolean?, width: (string|number)?, get: function?, set: function?, disabled: function?): table
---@field Toggle fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, tristate: boolean?, confirm: boolean?, width: (string|number)?, get: function?, set: function?, disabled: function?): table
---@field Description fun(self: LibAceConfigHelper, name: string, order: number): table
---@field Execute fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, func: function, image: string?, confirm: boolean?, width: (string|number)?, get: function?, set: function?, disabled: function?): table

---@class LibSharedMedia
---@field Fetch fun(self: LibSharedMedia, mediaType: string, name: string): string

---ElvUI's Toolkit adds these to every frame.
---@class Frame
---@field SetTemplate fun(self: Frame, template: string?, glossTex: string|boolean?, ignoreUpdates: boolean?)
---@field CreateShadow fun(self: Frame, size: number?)
---@field shadow? Frame the shadow CreateShadow made
---@field customBackdropAlpha? number the alpha SetTemplate gives the backdrop over the template's
---@field SetBackdropColor fun(self: Frame, r: number, g: number, b: number, a: number?) BackdropTemplateMixin's, which SetTemplate mixes in

---Polestar's paint kit (Theme.SkinKit): what the painters use of it.
---@class PolestarSkinKit
---@field store fun(frame: table): table a table on the frame for the skin's own pieces, hidden when another skin paints it
---@field bare fun(frame: table) Polestar's fills, borders and shadow on the frame hidden

---Polestar's theme (Theme\Theme.lua, Theme\SkinApi.lua): what the plugin uses of it.
---@class PolestarTheme
---@field API_VERSION number the Skin API's version
---@field RegisterSkin fun(id: string, spec: table): boolean, string?
---@field SkinInfo fun(id: string): table?
---@field Refresh fun() everything painted again, the palette built anew
---@field GroundAlpha fun(): number the window opacity of Polestar's settings
---@field SkinKit PolestarSkinKit

---Polestar's global; nil without Polestar, which the plugin only reads once Polestar is loaded.
---@class PolestarGlobal
---@field Theme PolestarTheme
---@field UI {JourneyPanel: {frame: Frame?, Refresh: function}?}? the guide window's Journey panel (UI\JourneyPanel.lua)
---@field Get fun(path: string): any a setting by its path (Core\Init.lua), such as "ui.skin"
---@field Set fun(path: string, value: any) a setting written; Polestar acts on it at once

---@type PolestarGlobal
Polestar = nil

---LibElvLook-1.0 (Libs\), the part the plugin uses. Its own annotations stay out of the LS: they type
---ElvUI as possibly nil, which it never is here (RequiredDeps).
---@class LibElvLook
---@field HasShadowAddon fun(self: LibElvLook): boolean Eltruism or WindTools loaded, its shadows on or not
---@field SetShadow fun(self: LibElvLook, frame: Frame, wanted: boolean?): boolean shows or hides the shadow; false: none

---Eltruism's addon object: ShadowColor colours a shadow CreateShadow made.
---@class EltruismAddon
---@field ShadowColor fun(self: EltruismAddon, shadow: Frame?)

---@type EltruismAddon?
ElvUI_EltreumUI = nil

---Eltruism's shadow settings in ElvUI's profile (E.db.ElvUI_EltreumUI.skins.shadow).
---@class EltruismShadowSettings
---@field enable boolean
---@field length number

---WindTools' skin settings in ElvUI's private settings (E.private.WT.skins).
---@class WindToolsSkinSettings
---@field enable boolean
---@field shadow boolean

---WindTools' global: its namespace, [1] the addon with its modules.
---@class WindToolsGlobal
---@field [1] {Modules: {Skins: {CreateShadow: fun(self: table, frame: table)}}}

---@type WindToolsGlobal?
WindTools = nil

---The plugin's settings in ElvUI's profile (E.db[NAME]).
---@class ElvUIPolestarSkinSettings
---@field shadow boolean Eltruism's or WindTools' shadow round Polestar's windows
---@field font boolean ElvUI's general font for Polestar's text
---@field tabStyle string one of ns.tabStyles: how the selected tab is marked
---@field autoRoute boolean ElvUI's look on PolestarAutoRoute's own frames

---Polestar.lua.
---@class ElvUIPolestarSkinPolestar
---@field ID string the skin's id in Polestar
---@field registered boolean? Polestar took the skin
---@field Register fun()
---@field Refresh fun()
---@field InUse fun(): boolean the skin is the one picked in Polestar
---@field Use fun() the skin picked in Polestar

---Install.lua.
---@class ElvUIPolestarSkinInstall
---@field Done fun(): boolean
---@field Finish fun()
---@field Queue fun(again: boolean?)

---_DebugLog's global (a window of log tabs); nil when it is not loaded.
---@class DebugLogApi
---@field DebugLog fun(tab: string, format: string, ...: string) adds a line to the tab, made on first use

---@type DebugLogApi?
DLAPI = nil

---The addon's private namespace, shared by its files.
---@class ElvUIPolestarSkinNamespace
---@field NAME string
---@field tabStyles {gloss: string, bar: string, outline: string, text: string, plain: string}
---@field db fun(): ElvUIPolestarSkinSettings
---@field Update fun()
---@field InsertOptions fun()
---@field Polestar ElvUIPolestarSkinPolestar
---@field Install ElvUIPolestarSkinInstall
---@field AutoRoute {Skin: fun()} AutoRoute.lua
---@field Log fun(category: string, text: string, problem: string?)
