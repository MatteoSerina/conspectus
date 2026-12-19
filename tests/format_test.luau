--!strict
local check = require("./support/check")
local format = require("../lib/format")

check.test("percent rounds down and handles zero totals", function()
    check.eq(format.percent(3, 8), 37)
    check.eq(format.percent(8, 8), 100)
    check.eq(format.percent(0, 0), 0)
end)

check.test("iso_to_epoch parses UTC timestamps with or without milliseconds", function()
    check.eq(format.iso_to_epoch("1970-01-01T00:00:00Z"), 0)
    check.eq(format.iso_to_epoch("2026-12-18T21:27:54.518Z"), 1797629274)
    check.eq(format.iso_to_epoch("2000-02-29T12:00:00.000Z"), 951825600)
    check.eq(format.iso_to_epoch("not a date"), nil)
end)

check.test("age turns a timestamp into short English text", function()
    local now = 1797629274 -- 2026-12-18T21:27:54Z
    check.eq(format.age("2026-12-18T21:27:30.000Z", now), "now")
    check.eq(format.age("2026-12-18T21:25:54.000Z", now), "2 min ago")
    check.eq(format.age("2026-12-18T18:27:54.000Z", now), "3 h ago")
    check.eq(format.age("2026-12-17T20:00:00.000Z", now), "yesterday")
    check.eq(format.age("2026-12-15T21:27:54.000Z", now), "3 days ago")
    check.eq(format.age("2026-12-19T00:00:00.000Z", now), "now")
    check.eq(format.age("garbage", now), "")
end)

check.test("short_path abbreviates the home folder", function()
    check.eq(format.short_path("/home/u/dev/conspectus", "/home/u"), "~/dev/conspectus")
    check.eq(format.short_path("/home/u", "/home/u"), "~")
    check.eq(format.short_path("/home/user2/x", "/home/u"), "/home/user2/x")
    check.eq(format.short_path("/srv/x", nil), "/srv/x")
end)

check.test("file urls round-trip paths with spaces and special characters", function()
    local path = "/home/u/My Repo/openspec/changes/add-x/tasks.md"
    local url = format.file_url(path)
    check.eq(url, "tern-conspectus:open?path=%2Fhome%2Fu%2FMy%20Repo%2Fopenspec%2Fchanges%2Fadd-x%2Ftasks.md")
    check.eq(format.parse_file_url(url), path)
end)

check.test("parse_file_url rejects other urls", function()
    check.eq(format.parse_file_url("https://example.com"), nil)
    check.eq(format.parse_file_url("tern-conspectus:other?path=%2Fa"), nil)
    check.eq(format.parse_file_url("tern-conspectus:open?path="), nil)
end)

check.done("format_test")
