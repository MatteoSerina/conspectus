--!strict
-- Contract tests for lib/watch.luau.
local check = require("./support/check")
local fakefs = require("./support/fakefs")
local watch = require("../lib/watch")

local function project(): { [string]: string }
	return {
		["/r/openspec/changes/fix/proposal.md"] = "## Why\nx",
		["/r/openspec/changes/fix/design.md"] = "## Decisions\nkeep",
		["/r/openspec/changes/fix/tasks.md"] = "- [ ] 1.1 a",
		["/r/openspec/changes/fix/specs/auth/spec.md"] = "## ADDED Requirements",
		["/r/openspec/changes/archive/2026-01-01-old/proposal.md"] = "old",
		["/r/openspec/specs/auth/spec.md"] = "# auth",
		["/r/openspec/README.md"] = "readme",
	}
end

check.test("same content, same fingerprint", function()
	check.eq(watch.fingerprint("/r", fakefs.new(project())), watch.fingerprint("/r", fakefs.new(project())))
end)

check.test("design, delta spec and current spec edits change it", function()
	local base = watch.fingerprint("/r", fakefs.new(project()))
	for _, path in { "/r/openspec/changes/fix/design.md", "/r/openspec/changes/fix/specs/auth/spec.md", "/r/openspec/specs/auth/spec.md" } do
		local files = project()
		files[path] ..= "\nedit"
		check.truthy(watch.fingerprint("/r", fakefs.new(files)) ~= base, path)
	end
end)

check.test("archived changes and other files do not count", function()
	local base = watch.fingerprint("/r", fakefs.new(project()))
	local files = project()
	files["/r/openspec/changes/archive/2026-01-01-old/proposal.md"] = "edited"
	files["/r/openspec/README.md"] = "edited"
	check.eq(watch.fingerprint("/r", fakefs.new(files)), base)
end)

check.done("watch_test")
