--!strict
-- Contract tests for lib/link.luau.
local check = require("./support/check")
local link = require("../lib/link")

check.test("url encodes the path and adds the line", function()
	check.eq(link.url("/home/u/a b.md"), "tern-conspectus:open?path=%2Fhome%2Fu%2Fa%20b.md")
	check.eq(link.url("/r/spec.md", 27), "tern-conspectus:open?path=%2Fr%2Fspec.md&line=27")
	check.eq(link.url("/r/spec.md", 0), "tern-conspectus:open?path=%2Fr%2Fspec.md")
end)

check.test("parse reverses url", function()
	local p, l = link.parse(link.url("/home/u/dev/shop-api/openspec/specs/auth/spec.md", 5))
	check.eq(p, "/home/u/dev/shop-api/openspec/specs/auth/spec.md")
	check.eq(l, 5)
	p, l = link.parse("tern-conspectus:open?path=%2Fr%2Fdesign.md")
	check.eq(p, "/r/design.md")
	check.eq(l, nil)
end)

check.test("parse rejects other links", function()
	check.eq({ link.parse("https://example.com") }, {})
	check.eq({ link.parse("tern-conspectus:open?path=relative.md") }, {})
	check.eq({ link.parse("tern-conspectus:open?path=%2Fr&x=1") }, {})
end)

check.done("link_test")
