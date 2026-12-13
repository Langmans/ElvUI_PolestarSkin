-- The log for _DebugLog (Debug.lua), on a stand-in for that addon's DLAPI.

describe("the debug log", function()
    local lines
    before_each(function()
        lines = {}
        _G.DLAPI = {
            DebugLog = function(tab, format, ...)
                lines[#lines + 1] = tab .. ": " .. format:format(...)
            end,
        }
    end)
    after_each(function()
        _G.DLAPI = nil
    end)

    it("has the skin's registration, in a tab under the folder name", function()
        NewClient({ name = "Tester" })
        assert.are.same({ "Tester: skin~registered with Polestar, Skin API 2" }, lines)
    end)

    it("says why Polestar does not have the skin", function()
        NewClient({ polestarApi = 1 })
        assert.are.same({ "ElvUI_PolestarSkin: WARN~skin~Polestar's Skin API is too old: 1" }, lines)
        lines = {}
        NewClient({ polestarRefuses = "unknown token" })
        assert.are.same({ "ElvUI_PolestarSkin: WARN~skin~refused: unknown token" }, lines)
    end)

    it("has PolestarAutoRoute's frames, and which are not there", function()
        local client = NewClient({ autoRoute = true })
        client:AutoRouteBlock()
        assert.are.equal("ElvUI_PolestarSkin: autoroute~button", lines[2])
        assert.are.equal("ElvUI_PolestarSkin: autoroute~options panel", lines[3])
        lines = {}
        NewClient({ autoRoute = true, autoRouteBare = true })
        assert.are.equal("ElvUI_PolestarSkin: WARN~autoroute~not found: button", lines[2])
        assert.are.equal("ElvUI_PolestarSkin: WARN~autoroute~not found: options panel", lines[3])
    end)

    it("keeps a | from colouring the line, a ~ from ending a flag, and a % as it is", function()
        local log = NewClient().ns.Log
        lines = {}
        log("skin", "a | b ~8 100%")
        assert.are.same({ "ElvUI_PolestarSkin: skin~a || b ≈8 100%" }, lines)
    end)
end)
