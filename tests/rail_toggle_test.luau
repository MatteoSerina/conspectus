--!strict
-- View test: the rail collapses to just the Conspectus mark.
-- host.luau cannot be required here without Tern's global `tern`, so the activate()
-- behaviour (collapse on opening a requirement document) is covered by the view-level
-- tests below plus manual verification in Tern.
local check = require("./support/check")
local view = require("../lib/view")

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

local function has_class(node: any, class: string): boolean
    local props = node.props or {}
    local cls = props.class
    if type(cls) ~= "string" then
        return false
    end
    for part in cls:gmatch("%S+") do
        if part == class then
            return true
        end
    end
    return false
end

local function find(node: any, pred: (any) -> boolean): any?
    if pred(node) then
        return node
    end
    local children = node.children
    if type(children) == "table" then
        for _, c in children do
            local found = find(c, pred)
            if found then
                return found
            end
        end
    end
    return nil
end

local function base_state(rail_collapsed: boolean): any
    return {
        root = "/test",
        start = "/test",
        rows = {},
        specs = {
            { id = "auth", requirements = 5 },
            { id = "checkout", requirements = 9 },
        },
        open_path = nil,
        bin = nil,
        bin_tried = {},
        error = nil,
        last_ok = nil,
        flash_until = 0,
        stopped = false,
        nav = { area = "rail", rail = 1, item = 1, typing = false, filter = "" },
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
        rail_collapsed = rail_collapsed,
        cursor = nil,
    }
end

check.test("rail open shows brand, Product today and the rail head", function()
    local ui = make_ui()
    local result = view.build(base_state(false), ui, os.time(), 100)
    local rail = find(result.main, function(n) return has_class(n, "cs-rail") end)
    check.truthy(rail, "rail present")
    check.truthy(not has_class(rail, "cs-collapsed"), "rail is not collapsed")
    check.truthy(find(rail, function(n) return has_class(n, "cs-brand") end), "brand present")
    check.truthy(find(rail, function(n) return has_class(n, "cs-ri") end), "Product today entry present")
    check.truthy(find(rail, function(n) return has_class(n, "cs-rail-head") end), "rail head present")
end)

check.test("rail collapsed shows only the brand and the brand toggles it", function()
    local ui = make_ui()
    local result = view.build(base_state(true), ui, os.time(), 100)
    local rail = find(result.main, function(n) return has_class(n, "cs-rail") end)
    check.truthy(rail, "rail present")
    check.truthy(has_class(rail, "cs-collapsed"), "rail is collapsed")
    local children = rail.children or {}
    check.eq(#children, 1, "only the brand")
    local brand = children[1]
    check.truthy(has_class(brand, "cs-brand"), "the only child is the brand")
    local actions = (brand.props or {}).actions
    check.truthy(actions and actions.click == "rail_toggle", "the brand toggles the rail")
end)

check.test("today-view cards carry a path so activate() can collapse the rail", function()
    local ui = make_ui()
    local state = base_state(false)
    state.capability = "auth"
    state.spec_cache["auth"] = {
        { op = "CURRENT", name = "Login", text = "text", old_text = nil, missing = false, scenarios = {}, line = 5 },
    }
    state.nav = { area = "map", rail = 1, item = 1, typing = false, filter = "" }
    local m = view.model(state)
    check.eq(m.mode, "today", "state should be in today mode")
    local card = nil
    for _, it in ipairs(m.items) do
        if it.kind == "card" then
            card = it
            break
        end
    end
    check.truthy(card, "today view should expose at least one card")
    check.truthy(card.path and card.path ~= "", "card must carry a path to open its document beside the panel")
end)

check.test("brand in no-root state has no rail_toggle action", function()
    local ui = make_ui()
    local state = base_state(false)
    state.root = nil -- triggers the no_root view
    local result = view.build(state, ui, os.time(), 100)
    local brand = find(result.main, function(n) return has_class(n, "cs-brand") end)
    check.truthy(brand, "brand present in no-root state")
    local actions = (brand.props or {}).actions
    check.truthy(not actions or not actions.click, "brand in no-root state must not toggle the rail")
end)

check.done("rail_toggle_test")
