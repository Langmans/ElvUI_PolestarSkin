local L = LibStub("AceLocale-3.0"):NewLocale((...), "enUS", true)

-- One line per string: a line StyLua splits after the "=" counts as missed in CI's coverage.
-- stylua: ignore start
L.TITLE = "Polestar Skin"
L.DESC = "Adds an ElvUI skin to Polestar: pick \"ElvUI\" in Polestar's own skin settings. It takes ElvUI's colours, font, borders and backdrops, and follows them when they change."

L.SKIN_NAME = "ElvUI"
L.SKIN_DESC = "ElvUI's look: its backdrops, borders and colours, its font, and its value colour as the accent."

L.shadow_TITLE = "Shadows"
L.shadow_DESC = "Eltruism's or WindTools' shadow round Polestar's windows, while that addon's own shadows are on. Polestar's own shadow is off in this skin either way."
L.font_TITLE = "ElvUI's font"
L.font_DESC = "Polestar's text in ElvUI's general font. Off: Polestar's own font choice."
L.tabStyle_TITLE = "Tab style"
L.tabStyle_DESC = "How Polestar's tabs (Guides, Dungeons, Alts) mark the selected one. In every style but Plain a tab's border lights in ElvUI's value colour under the pointer. The tabs at the top of Polestar's settings keep Polestar's own look."
L.tabStyle_gloss = "Gloss: filled with the value colour, as ElvUI's settings tabs with Eltruism"
L.tabStyle_bar ="Bar: Polestar's accent bar under it"
L.tabStyle_outline = "Outline: a border in the value colour"
L.tabStyle_text = "Text: only its brighter text, as ElvUI's tabs"
L.tabStyle_plain = "Plain: no box, only the text and the bar"
-- stylua: ignore end
