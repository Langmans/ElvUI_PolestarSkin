# ElvUI Polestar Skin

An ElvUI plugin that adds an **ElvUI** skin to **Polestar**, for WoW: Forever.

> [!NOTE]
> **Inspiration:** I use Polestar in an ElvUI interface and wanted it to look like the rest of it,
> as my skins for RestedXP and Zygor do.

- **Polestar's own skin list**: the skin shows up next to Polestar's own (Vellum, Hairline, ...).
  Pick "ElvUI" there; switching back to another skin takes it all off again.
- **ElvUI's look**: Polestar's windows and the panels inside them on ElvUI's transparent backdrop,
  its buttons, drop-downs, fields, check boxes and tabs on ElvUI's default one, all in ElvUI's
  border colour. Under the pointer, and on a focused field or the selected tab, the border lights
  in ElvUI's value colour, as ElvUI's own buttons do. Polestar's window opacity setting still
  applies.
- **Tab style of your choice**: by default the tabs sit on ElvUI's gloss texture (General > Media)
  with the selected one filled in the value colour, as Eltruism has the tabs in ElvUI's own
  settings. Or the selected tab marked by Polestar's accent bar, by a value-colour outline, only by
  its brighter text, or plain text with the bar and no box. The tabs at the top of Polestar's settings page have no skin kind in Polestar and
  keep its own look.
- **ElvUI's colours and font**: ElvUI's backdrop, border and value colours become Polestar's
  palette (the value colour is the accent), and ElvUI's general font its text, followed when you
  change them in ElvUI. Your own accent in Polestar's settings still wins.
- **Shadows**: with Eltruism or WindTools loaded and that addon's own shadow option on, Polestar's
  windows get its shadow. Polestar's own shadow is off in this skin.

- **PolestarAutoRoute**: its route already shows in Polestar's window, so the skin covers it. Its
  own frames get ElvUI's skins too: the floating Recalculate route button, the fold icon of its
  block in the guide window (ElvUI's plus and minus), and its options panel (`/psroute`). A switch
  under `/ec` > Polestar Skin, taking effect at the next reload.

Polestar, PolestarAutoRoute, Eltruism and WindTools are optional; without Polestar the plugin does
nothing.

## Use

At the first login with the plugin (after ElvUI's own installer), a short installer asks whether
to make ElvUI the skin in Polestar; it switches at once, no reload needed. Later: the button **Use
the ElvUI skin** under `/ec` > **Polestar Skin**, or pick **ElvUI** in Polestar's own skin settings
(`/ps` > Look > Theme > Colour > Skin & accent). Also under `/ec` > Polestar Skin: the installer
again, whether Polestar takes ElvUI's font, whether its windows get Eltruism's or WindTools'
shadow, and the tab style.

## How it works

The skin is registered through Polestar's Skin API (`Polestar.Theme.RegisterSkin`, API 2), so
nothing of Polestar's is hooked or changed:

- Each painter lets Polestar paint its own look first (`base`), takes Polestar's fills, borders
  and shadow off (`kit.bare`), and puts ElvUI's `SetTemplate` on a backdrop frame one level under
  the painted frame. That frame lives in the paint kit's store (`kit.store`), which Polestar hides
  when another skin paints the frame. Polestar's hover washes, glyphs and tab lines stay.
- The colours and font come from the skin's resolver, which Polestar asks whenever it builds its
  palette. After ElvUI reads its media again (`E:UpdateMedia`) and after a setting changes, the
  plugin calls `Theme.Refresh`.
- PolestarAutoRoute's frames are outside the Skin API: ElvUI's Skins runs the plugin's callback
  once that addon is loaded. The button is found by its name; the options panel's pieces (cards,
  check boxes, buttons, slider, scroll bar, the progress bar in the value colour) each time the
  panel shows, so rows it adds later are
  skinned too; the fold icon under Polestar's Journey panel after its refresh, swapped to ElvUI's
  textures whenever PolestarAutoRoute sets Blizzard's. Anything not found is left alone.
- The skin's id in Polestar is the folder name. The installer and the button pick it by writing
  Polestar's `ui.skin` setting through `Polestar.Set`, as Polestar's own look cards do, so Polestar
  repaints at once. The installer counts as run once it is finished or skipped, or when ElvUI is
  Polestar's skin already; it is kept per character in ElvUI's private settings.
- The shadows come from [LibElvLook-1.0](https://github.com/Langmans/LibElvLook-1.0), which
  reads Eltruism's and WindTools' shadow options and makes the shadow the way that addon does.

With _DebugLog installed, `Debug.lua` logs what the plugin registers and skins in a tab of its own
under `/dl`.

## Development

`lua tests/check.lua` runs StyLua, WoW Lua LS, the busted specs and the coverage check (100%).
It first fetches `Libs/` from the `.pkgmeta` externals, at the tag a release uses;
`lua tests/check.lua libs` does only that, for instance in the game folder's worktree.
`tests/setup-lua.ps1` sets up Lua 5.1 and the test rocks in `.lua\`. `InGame/Tests.lua` holds
WoWUnit tests that check, in the game, what the specs' test client assumes about ElvUI, Polestar,
Eltruism and WindTools; it is only in development builds.

## License

MIT, see [LICENSE](LICENSE).
