--!strict
-- Reads progress details from the text of a tasks.md file.
-- Contract: tests/tasks_test.luau. Design: D5b.

export type Group = { title: string, done: number, total: number }
export type TasksInfo = { groups: { Group }, done: number, total: number, next: string? }

local tasks = {}

-- Rules:
-- * A line that starts with "## " opens a group. The title is the rest of the line, trimmed.
-- * A task is a line like "- [ ] text", "- [x] text", "- [X] text" or "* [ ] text", maybe indented.
-- * A task counts in the totals even before the first group, but then belongs to no group.
-- * `next` is the text of the first unchecked task, trimmed, with every backtick removed.
-- * Accept "\n" and "\r\n" line endings.
function tasks.parse(text: string): TasksInfo
    local groups: { Group } = {}
    local current_group: Group? = nil
    local done = 0
    local total = 0
    local next_task: string? = nil
    local normalized = string.gsub(text, "\r\n", "\n")

    for line in string.gmatch(normalized .. "\n", "(.-)\n") do
        local heading = string.match(line, "^## (.*)$")
        if heading ~= nil then
            local group: Group = { title = string.match(heading, "^%s*(.-)%s*$") :: string, done = 0, total = 0 }
            table.insert(groups, group)
            current_group = group
        else
            local state, description = string.match(line, "^%s*[-*]%s+%[([ xX])%]%s+(.+)$")
            if state ~= nil and description ~= nil then
                total += 1
                if current_group ~= nil then
                    current_group.total += 1
                end

                if state == "x" or state == "X" then
                    done += 1
                    if current_group ~= nil then
                        current_group.done += 1
                    end
                elseif next_task == nil then
                    local trimmed = string.match(description, "^%s*(.-)%s*$") :: string
                    next_task = string.gsub(trimmed, "`", "")
                end
            end
        end
    end

    return { groups = groups, done = done, total = total, next = next_task }
end

return tasks
