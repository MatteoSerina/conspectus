--!strict
-- Tiny assertion helpers for the test files. Each test file runs with `luau tests/<name>_test.luau`
-- and raises an error on the first failure.

local check = {}

local function show(value: any): string
    if type(value) == "string" then
        return string.format("%q", value)
    end
    if type(value) ~= "table" then
        return tostring(value)
    end
    local keys = {}
    for k in value do
        table.insert(keys, k)
    end
    table.sort(keys, function(a, b)
        return tostring(a) < tostring(b)
    end)
    local parts = {}
    for _, k in keys do
        table.insert(parts, tostring(k) .. "=" .. show(value[k]))
    end
    return "{" .. table.concat(parts, ", ") .. "}"
end

local function deep_equal(a: any, b: any): boolean
    if type(a) ~= type(b) then
        return false
    end
    if type(a) ~= "table" then
        return a == b
    end
    for k, v in a do
        if not deep_equal(v, b[k]) then
            return false
        end
    end
    for k in b do
        if a[k] == nil then
            return false
        end
    end
    return true
end

local current = "?"
local passed = 0

-- Runs one named test case.
function check.test(name: string, fn: () -> ())
    current = name
    fn()
    passed += 1
end

function check.eq(actual: any, expected: any, label: string?)
    if not deep_equal(actual, expected) then
        error(
            string.format(
                "FAIL [%s] %s\n  expected: %s\n  actual:   %s",
                current,
                label or "",
                show(expected),
                show(actual)
            ),
            2
        )
    end
end

function check.truthy(value: any, label: string?)
    if not value then
        error(string.format("FAIL [%s] %s: expected a truthy value, got %s", current, label or "", show(value)), 2)
    end
end

-- Prints the summary line. Call it at the end of each test file.
function check.done(file: string)
    print(string.format("ok  %s (%d tests)", file, passed))
end

return check
