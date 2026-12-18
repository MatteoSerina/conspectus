--!strict
-- Lists changes, change files and specs on disk.
-- Contract: tests/files_test.luau. Design: D5b.

-- The subset of tern.fs the plugin uses. In the plugin pass tern.fs; in the tests pass tests/support/fakefs.
export type Fs = {
	exists: (path: string) -> boolean,
	list: (path: string) -> { string },
	read: (path: string) -> string?,
}

local files = {}

-- Names of the folders in `<root>/openspec/changes`, sorted.
-- Skips "archive" and any name that contains a dot (plain files such as README.md).
-- Returns {} when the folder does not exist. Never call fs.list on a missing folder: it raises.
function files.open_changes(root: string, fs: Fs): { string }
	error("TODO: implement files.open_changes (see tests/files_test.luau)")
end

-- Markdown files of one change, as paths relative to the change folder, in this order:
-- "proposal.md", "design.md", "tasks.md" (only the ones that exist),
-- then "specs/<capability>/spec.md" for each capability folder that has a spec.md, sorted by capability.
function files.change_files(root: string, name: string, fs: Fs): { string }
	error("TODO: implement files.change_files (see tests/files_test.luau)")
end

-- Ids of the folders in `<root>/openspec/specs` that contain a spec.md, sorted.
function files.spec_ids(root: string, fs: Fs): { string }
	error("TODO: implement files.spec_ids (see tests/files_test.luau)")
end

-- For each spec id, how many of the given changes contain `specs/<id>/spec.md`.
-- Ids that no change touches are absent from the result.
function files.touched_specs(root: string, names: { string }, fs: Fs): { [string]: number }
	error("TODO: implement files.touched_specs (see tests/files_test.luau)")
end

return files
