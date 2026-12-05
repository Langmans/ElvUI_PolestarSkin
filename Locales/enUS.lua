local L = LibStub("AceLocale-3.0"):NewLocale((...), "enUS", true)

-- One line per string: a line StyLua splits after the "=" counts as missed in CI's coverage.
-- stylua: ignore start
L.TITLE = "Polestar Skin"
L.DESC = "Adds an ElvUI skin to Polestar: pick \"ElvUI\" in Polestar's own skin settings. It takes ElvUI's colours, font, borders and backdrops, and follows them when they change."

L.SKIN_NAME = "ElvUI"
L.SKIN_DESC = "ElvUI's look: its backdrops, borders and colours, its font, and its value colour as the accent."

L.USE = "Use the ElvUI skin"
L.USE_DESC = "Picks ElvUI in Polestar's skin settings, at once, no reload needed. Greyed out while it is Polestar's skin already."
L.USE_TITLE = "Polestar's look"
L.USE_PAGE = "Make ElvUI the skin in Polestar? Its windows take ElvUI's backdrops, borders, colours and font at once. Another skin can be picked any time in Polestar's own settings (/ps > Look > Theme)."
L.KEEP = "Keep Polestar's"
L.INSTALL_TITLE = "Polestar Skin Installation"
L.INSTALL_AGAIN = "Run the installer"
L.WELCOME = "Welcome"
L.WELCOME_DESC = "This sets up ElvUI's look for Polestar. Everything can be changed later under /ec > Polestar Skin."
L.WELCOME_SKIP = "Skip to leave Polestar's skin as it is."
L.SKIP = "Skip"
L.FINISHED = "Finished"
L.FINISHED_DESC = "That's all: no reload needed."
L.FINISH = "Finish"

L.shadow_TITLE = "Shadows"
L.shadow_DESC = "Eltruism's or WindTools' shadow round Polestar's windows, while that addon's own shadows are on. Polestar's own shadow is off in this skin either way."
L.font_TITLE = "ElvUI's font"
L.font_DESC = "Polestar's text in ElvUI's general font. Off: Polestar's own font choice."
L.tabStyle_TITLE = "Tab style"
L.tabStyle_DESC = "How Polestar's tabs (Guides, Dungeons, Characters) mark the selected one.\n\nGloss: on ElvUI's gloss texture, the selected tab filled with the value colour, as ElvUI's own settings tabs with Eltruism.\nBar: Polestar's accent bar under the selected tab.\nOutline: the selected tab outlined in the value colour.\nText: only its brighter text.\nPlain: no box, only the text and Polestar's bar.\n\nIn every style but Plain a tab's border lights in the value colour under the pointer. The tabs at the top of Polestar's settings keep Polestar's own look."
L.tabStyle_gloss = "Gloss"
L.tabStyle_bar = "Bar"
L.tabStyle_outline = "Outline"
L.tabStyle_text = "Text"
L.tabStyle_plain = "Plain"
L.autoRoute_TITLE = "PolestarAutoRoute"
L.autoRoute_DESC = "ElvUI's look on PolestarAutoRoute's own frames: its Recalculate route button, the fold icon of its block in the guide window, and its options panel (/psroute). Takes effect at the next /reload."
-- stylua: ignore end
