--!strict

local link = require("./lib/link")

-- Il `cx` dei callback di Tern (command e route.link) non espone `session` con un tipo
-- pieno sotto luau-lsp. Definiamo un tipo strutturale minimo con i soli membri che
-- usiamo, così possiamo fare cast senza perdere il controllo sul resto del codice.
type SessionCapableCx = {
    session: {
        sessions: (any) -> { any },
        panes: (any) -> { any },
        tab_of: (any, number) -> number?,
        tabs: (any) -> { any },
        focused: (any) -> number?,
        pane: (any, any) -> any?,
    },
    layout: { focus: (any, number) -> () },
    docs: { open: (any, string, { how: string?, line: number? }) -> any? },
    new_block: (string, { string }?, string) -> any?,
}

local function cx_session(cx: SessionCapableCx)
    return cx.session
end

-- Risale da una pane alla sessione che la possiede, passando per il suo tab.
-- `PaneInfo` non espone la sessione direttamente: bisogna passare per `tab_of` e `tabs`.
local function current_session_id(cx: SessionCapableCx): number?
    local sessions = cx_session(cx):sessions()
    if sessions == nil then
        return nil
    end
    for _, s in ipairs(sessions) do
        if s.current then
            return s.id
        end
    end
    return nil
end

local function pane_session_id(cx: SessionCapableCx, pane_id: number): number?
    local tab_id = cx_session(cx):tab_of(pane_id)
    if tab_id == nil then
        return nil
    end
    local tabs = cx_session(cx):tabs()
    if tabs == nil then
        return nil
    end
    for _, t in ipairs(tabs) do
        if t.id == tab_id then
            return t.session
        end
    end
    return nil
end

local function pane_in_current_session(cx: SessionCapableCx, pane_id: number): boolean
    local cur = current_session_id(cx)
    if cur == nil then
        -- Non possiamo determinare la sessione: preserva il comportamento attuale.
        return true
    end
    return pane_session_id(cx, pane_id) == cur
end

-- Ultimo pane file usato per aprire un documento, keyed per sessione.
local doc_pane_by_session: { [number]: number? } = {}

local function get_doc_pane(cx: SessionCapableCx): number?
    local cur = current_session_id(cx)
    if cur == nil then
        return nil
    end
    return doc_pane_by_session[cur]
end

local function set_doc_pane(cx: SessionCapableCx, pane_id: number?)
    local cur = current_session_id(cx)
    if cur == nil then
        return
    end
    doc_pane_by_session[cur] = pane_id
end

tern.command({
    id = "dashboard",
    title = "Conspectus: OpenSpec Dashboard",
    keys = { "ctrl+alt+o" },
    run = function(cx)
        local cxi = cx :: SessionCapableCx
        -- Riutilizza la pane Conspectus solo se appartiene alla sessione corrente.
        local panes = cx_session(cxi):panes()
        for _, pane in ipairs(panes) do
            if pane.kind == "plugin" and pane.title == "Conspectus" and pane_in_current_session(cxi, pane.pane) then
                cxi.layout:focus(pane.pane)
                return
            end
        end

        local focused = cx_session(cxi):focused()
        local info = focused and cx_session(cxi):pane(focused)
        local cwd = ""
        if info and type(info) == "table" then
            local pane_info = info :: { cwd: string? }
            cwd = pane_info.cwd or ""
        end
        cxi.new_block("conspectus.dashboard", { cwd }, "tab")
    end,
})

tern.route.link(function(l, cx)
    local cxi = cx :: SessionCapableCx
    local path, line = link.parse(l.url)
    if path == nil then
        return nil
    end
    local panes = cx_session(cxi):panes()
    -- Riutilizza un file pane già aperto con lo stesso path (nessun filtro sessione:
    -- il path identifica univocamente il documento nella finestra).
    for _, pane in ipairs(panes) do
        if pane.kind == "file" and pane.path == path then
            cxi.layout:focus(pane.pane)
            set_doc_pane(cxi, pane.pane)
            cxi.docs:open(path, { how = "replace", line = line })
            return { handled = true }
        end
    end
    -- Focus the Conspectus block when it is open (nessun filtro sessione: basta che sia nella finestra).
    for _, pane in ipairs(panes) do
        if pane.kind == "plugin" and pane.title == "Conspectus" then
            cxi.layout:focus(pane.pane)
            break
        end
    end

    local existing_id = get_doc_pane(cxi)
    local existing = existing_id and cx_session(cxi):pane(existing_id)
    local source = cx_session(cxi):pane(l.pane)
    local same_tab = source == nil or (existing ~= nil and existing.tab == source.tab)
    if existing ~= nil and existing.kind == "file" and same_tab then
        cxi.layout:focus(existing.pane)
        set_doc_pane(cxi, existing.pane)
        cxi.docs:open(path, { how = "replace", line = line })
    else
        set_doc_pane(cxi, nil)
        cxi.docs:open(path, { how = "beside", line = line })
    end
    return { handled = true }
end)
