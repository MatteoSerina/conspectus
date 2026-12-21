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

local doc_pane: number? = nil

tern.route.link(function(l, cx)
    local path, line = link.parse(l.url)
    if path == nil then
        return nil
    end
    for _, pane in cx.session:panes() do
        if pane.kind == "file" and pane.path == path then
            cx.layout:focus(pane.pane)
            -- Reopen the same document at the new line; "replace" reuses the focused pane
            -- and moves it to the line (opening "beside" again would stack panes).
            doc_pane = cx.docs:open(path, { how = "replace", line = line })
            return { handled = true }
        end
    end
    -- Focus the Conspectus block when it is open.
    for _, pane in cx.session:panes() do
        if pane.kind == "plugin" and pane.title == "Conspectus" then
            cx.layout:focus(pane.pane)
            break
        end
    end

    local existing = doc_pane and cx.session:pane(doc_pane)
    local source = cx.session:pane(l.pane)
    local same_tab = source == nil or (existing ~= nil and existing.tab == source.tab)
    if existing ~= nil and existing.kind == "file" and same_tab then
        cx.layout:focus(existing.pane)
        doc_pane = cx.docs:open(path, { how = "replace", line = line })
    else
        doc_pane = cx.docs:open(path, { how = "beside", line = line })
    end
    return { handled = true }
end)
