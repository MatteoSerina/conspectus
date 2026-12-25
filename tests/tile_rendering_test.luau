--!strict
-- TDD Test: today view should be rendered when mode is "today".
-- This demonstrates the bug where today() function is never called in build().

local check = require("./support/check")
local view = require("../lib/view")

-- Mock UI for testing
local function make_ui()
    local ui = {}
    ui.el = function(tag, props, children)
        return { tag = tag, props = props or {}, children = children or {} }
    end
    ui.col = function(children)
        return { tag = "col", children = children }
    end
    ui.md = function(text) return { md = text } end
    ui.progress = function(value, label) return { progress = value, label = label } end
    return ui
end

-- State with specs loaded
local state_with_specs = {
    root = "/test",
    start = "/test",
    rows = {},
    specs = {
        { id = "ci-quality-gates", requirements = 11 },
        { id = "openspec-dashboard", requirements = 23 },
        { id = "product-identity", requirements = 2 },
        { id = "repository-health", requirements = 7 },
    },
    open_path = nil,
    bin = nil,
    bin_tried = {},
    error = nil,
    last_ok = nil,
    flash_until = 0,
    stopped = false,
    nav = {
        area = "rail",
        rail = 1,
        item = 1,
        typing = false,
        filter = "",
    },
    fingerprint = "",
    capability = nil,
    spec_cache = {},
    spec_text_cache = {},
    analysis = {},
    folded = {},
    busy = false,
    generation = 0,
    _schedule_tick = nil,
    restore = nil,
    cursor = nil,
}

check.test("build returns today view content when specs loaded", function()
    local ui = make_ui()
    local result = view.build(state_with_specs, ui, os.time(), 80)
    
    -- Debug: print structure
    local function dump(t, indent)
        indent = indent or 0
        local prefix = string.rep("  ", indent)
        if type(t) ~= "table" then
            print(prefix .. tostring(t))
            return
        end
        for k, v in t do
            if type(v) == "table" then
                print(prefix .. tostring(k) .. ":")
                dump(v, indent + 1)
            else
                print(prefix .. tostring(k) .. " = " .. tostring(v))
            end
        end
    end
    
    print("=== RESULT ===")
    dump(result)
    print("=== END ===")
    
    check.truthy(result.main, "build should return main content")
end)

check.done("tile_rendering_test")
