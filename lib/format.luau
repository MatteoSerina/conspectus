--!strict
-- Pure text helpers for the view and the window route. Contract: tests/format_test.luau.

local format = {}

-- floor(done * 100 / total); 0 when total is 0.
function format.percent(done: number, total: number): number
	error("TODO: implement format.percent")
end

-- Seconds since 1970-01-01 UTC for "YYYY-MM-DDTHH:MM:SS(.mmm)Z". nil when the text does not match.
-- Do not use os.time with a date table: it uses the local time zone. Compute days from the civil date.
function format.iso_to_epoch(iso: string): number?
	error("TODO: implement format.iso_to_epoch")
end

-- Short English age of `iso` relative to `now` (seconds since epoch, from os.time()):
-- under 60 s or in the future -> "now"; under 1 h -> "N min ago"; under 24 h -> "N h ago";
-- under 48 h -> "yesterday"; else "N days ago". "" when iso does not parse.
function format.age(iso: string, now: number): string
	error("TODO: implement format.age")
end

-- Replaces a leading `home` folder with "~". Leaves other paths unchanged.
function format.short_path(path: string, home: string?): string
	error("TODO: implement format.short_path")
end

-- "tern-conspectus:open?path=" followed by the percent-encoded path.
-- Keep letters, digits and - . _ ~ as they are; encode every other byte as %XX (upper case).
function format.file_url(path: string): string
	error("TODO: implement format.file_url")
end

-- The decoded path of a url made by file_url. nil for any other url or an empty path.
function format.parse_file_url(url: string): string?
	error("TODO: implement format.parse_file_url")
end

return format
