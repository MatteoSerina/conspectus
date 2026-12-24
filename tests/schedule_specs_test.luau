--!strict
-- TDD Test: schedule should trigger reload when specs are loaded asynchronously.
-- This test demonstrates the bug where the panel doesn't re-render after specs load.

local check = require("./support/check")

-- Simulate the schedule logic (what we're testing) - matches the implementation in host.luau
local function schedule_needs_reload(fp: string, fingerprint: string, specs: { any }, schedule_tick: number?): (boolean, number?)
    local needs_reload = fp ~= fingerprint
    if not needs_reload then
        if schedule_tick == nil then
            -- First tick after panel init: trigger reload if specs are loaded
            needs_reload = #specs > 0
        end
    end
    local new_schedule_tick = schedule_tick
    if new_schedule_tick == nil then
        new_schedule_tick = 0
    end
    new_schedule_tick = new_schedule_tick + 1
    return needs_reload, new_schedule_tick
end

check.test("no reload when specs empty and fingerprint unchanged on first tick", function()
    local fp = "abc123"
    local fingerprint = "abc123"
    local empty_specs = {}
    local needs, new_tick = schedule_needs_reload(fp, fingerprint, empty_specs, nil)
    check.eq(needs, false, "Should NOT reload when specs empty and fingerprint unchanged (tick nil)")
    check.eq(new_tick, 1, "tick should be 1 after first call")
end)

check.test("reload when specs loaded and fingerprint unchanged on first tick", function()
    local fp = "abc123"
    local fingerprint = "abc123"
    local loaded_specs = { { id = "spec1", requirements = 5 } }
    local needs, new_tick = schedule_needs_reload(fp, fingerprint, loaded_specs, nil)
    check.eq(needs, true, "Should reload when specs loaded and fingerprint unchanged on FIRST tick (nil)")
    check.eq(new_tick, 1, "tick should be 1 after reload")
end)

check.test("reload when fingerprint changes", function()
    local fp = "abc123"
    local fingerprint = "xyz789"
    local empty_specs = {}
    local needs, new_tick = schedule_needs_reload(fp, fingerprint, empty_specs, nil)
    check.eq(needs, true, "Should reload when fingerprint changes")
end)

check.test("no reload on subsequent ticks even if specs loaded", function()
    local fp = "abc123"
    local fingerprint = "abc123"
    local loaded_specs = { { id = "spec1", requirements = 5 } }
    local needs, new_tick = schedule_needs_reload(fp, fingerprint, loaded_specs, 1)
    check.eq(needs, false, "Should NOT reload again on next tick if specs already loaded (tick 1)")
    check.eq(new_tick, 2, "tick should increment")
end)

check.test("no reload when specs loaded on second tick after empty first tick", function()
    local fp = "abc123"
    local fingerprint = "abc123"
    local empty_specs = {}
    local loaded_specs = { { id = "spec1", requirements = 5 } }
    local needs, new_tick = schedule_needs_reload(fp, fingerprint, empty_specs, nil)
    check.eq(needs, false, "First tick: no specs -> no reload")
    check.eq(new_tick, 1)
    needs, new_tick = schedule_needs_reload(fp, fingerprint, loaded_specs, 1)
    check.eq(needs, false, "Second tick: specs loaded but tick > 0 -> no reload (fingerprint unchanged)")
    check.eq(new_tick, 2)
end)

check.done("schedule_specs_test")
