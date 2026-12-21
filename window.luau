--!strict

local link = require("./lib/link")

tern.command({
	id = "dashboard",
	title = "Conspectus: OpenSpec Dashboard",
	keys = { "ctrl+alt+o" },
	run = function(cx)
		for _, pane in cx.session:panes() do
			if pane.kind == "plugin" and pane.title == "Conspectus" then
				cx.layout:focus(pane.pane)
				return
			end
		end

		local focused = cx.session:focused()
		local info = focused and cx.session:pane(focused)
		local cwd = ""
		if info and type(info) == "table" then
			local pane_info = info :: { cwd: string? }
			cwd = pane_info.cwd or ""
		end
		cx:new_block("conspectus.dashboard", { cwd }, "tab")
	end,
})

tern.route.link(function(l, cx)
	local path, line = link.parse(l.url)
	if path == nil then
		return nil
	end
	-- Check if a Conspectus block is already open and focus it
	for _, pane in cx.session:panes() do
		if pane.kind == "plugin" and pane.title == "Conspectus" then
			cx.layout:focus(pane.pane)
			cx.docs:open(path, { how = "beside", line = line })
			return
		end
	end
	-- No Conspectus block open, create a new one and open the doc
	cx:new_block("conspectus.dashboard", { path }, "tab")
	cx.docs:open(path, { how = "beside", line = line })
end)