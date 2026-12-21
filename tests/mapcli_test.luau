--!strict
-- Contract tests: lib/mapcli.luau must decode the real output of OpenSpec CLI 2.4.1 (tests/fixtures/shop-api/).
local check = require("./support/check")
local json = require("./support/json")
local mapcli = require("../lib/mapcli")

local spec_auth = json.decode(require("./fixtures/shop-api/spec-auth"))
local change_fix = json.decode(require("./fixtures/shop-api/change-fix-login-timeout"))
local change_wish = json.decode(require("./fixtures/shop-api/change-add-wishlist-sharing"))
local validate_fix = json.decode(require("./fixtures/shop-api/validate-fix-login-timeout"))
local validate_wish = json.decode(require("./fixtures/shop-api/validate-add-wishlist-sharing"))

check.test("argv builders", function()
	check.eq(mapcli.show_spec_argv("openspec", "auth"), { "openspec", "show", "auth", "--type", "spec", "--json" })
	check.eq(
		mapcli.show_change_argv("/bin/openspec", "fix"),
		{ "/bin/openspec", "show", "fix", "--type", "change", "--json", "--deltas-only" }
	)
	check.eq(mapcli.validate_argv("openspec", "fix"), { "openspec", "validate", "fix", "--type", "change", "--json" })
end)

check.test("decodes a spec", function()
	local reqs = mapcli.decode_spec(spec_auth)
	check.eq(#reqs, 5)
	check.eq(reqs[1].name, "Login")
	check.eq(#reqs[1].scenarios, 2)
	check.eq(reqs[1].scenarios[1].name, "Valid credentials")
	check.eq(
		reqs[4].scenarios[1].text,
		"- **WHEN** 8 hours pass without a request\n- **THEN** the system ends the session"
	)
	check.eq(mapcli.decode_spec({}), {})
end)

check.test("decodes deltas, renamed included", function()
	local deltas = mapcli.decode_deltas(change_fix)
	check.eq(#deltas, 6)
	check.eq(deltas[1].capability, "audit-log")
	check.eq(deltas[1].op, "ADDED")
	check.eq(deltas[1].name, "Session expiry events")
	check.eq(deltas[3].op, "MODIFIED")
	check.eq(#(deltas[3].requirement :: any).scenarios, 3)
	check.eq(deltas[5].op, "REMOVED")
	check.eq(deltas[5].name, "Remember me")
	check.eq(deltas[6], { capability = "auth", op = "RENAMED", name = "Password recovery", from = "Password reset" })
	check.eq(mapcli.decode_deltas(change_wish), {})
end)

check.test("decodes validation issues", function()
	local issues = mapcli.decode_issues(validate_fix)
	check.eq(#issues, 1)
	check.eq(issues[1].level, "WARNING")
	check.eq(issues[1].path, "auth/spec.md")
	check.truthy(string.find(issues[1].message, 'scenario "Expired" is missing a THEN', 1, true) ~= nil)
	local wish = mapcli.decode_issues(validate_wish)
	check.eq(wish[1].level, "ERROR")
	check.eq(wish[1].path, "file")
end)

check.done("mapcli_test")
