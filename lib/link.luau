--!strict
-- Builds and parses the tern-conspectus: links that open a file at a line beside the panel.
-- Contract: tests/link_test.luau. Design: D19.

local link = {}

local PREFIX = "tern-conspectus:open?path="

-- "tern-conspectus:open?path=" .. percent-encoded path, then "&line=" .. line when line is given.
-- Every byte except A-Z a-z 0-9 - . _ ~ is encoded as %XX with uppercase hex ("/" becomes %2F).
function link.url(path: string, line: number?): string
	error("TODO: implement link.url (see tests/link_test.luau)")
end

-- The path and the line of a link made by link.url. Returns nil, nil for any other text,
-- and for a path that does not start with "/". The line is nil when the link has none.
function link.parse(url: string): (string?, number?)
	error("TODO: implement link.parse (see tests/link_test.luau)")
end

return link
