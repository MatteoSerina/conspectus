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
	error("TODO: implement tasks.parse (see tests/tasks_test.luau)")
end

return tasks
