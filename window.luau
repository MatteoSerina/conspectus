--!strict

local format = require("./lib/format")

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
        local cwd = (info and info.cwd) or ""
        cx:new_block("conspectus.dashboard", { cwd }, "tab")
    end,
})

local doc_pane: number? = nil

tern.route.link(function(link, cx)
    local path, separate = format.parse_open_url(link.url)
    if path == nil then
        return nil
    end

    for _, pane in cx.session:panes() do
        if pane.kind == "file" and pane.path == path then
            cx.layout:focus(pane.pane)
            doc_pane = pane.pane
            return { handled = true }
        end
    end

    if separate then
        doc_pane = cx.docs:open(path, { how = "beside" })
        return { handled = true }
    end

    local existing = doc_pane and cx.session:pane(doc_pane)
    local source = cx.session:pane(link.pane)
    local same_tab = source == nil or (existing ~= nil and existing.tab == source.tab)
    if existing ~= nil and existing.kind == "file" and same_tab then
        cx.layout:focus(existing.pane)
        doc_pane = cx.docs:open(path, { how = "replace" })
    else
        doc_pane = cx.docs:open(path, { how = "beside" })
    end
    return { handled = true }
end)
