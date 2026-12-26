--!strict
-- Types shared by host.luau and lib/view.luau. No logic. Design: D22.

local cli = require("./cli")
local tasks = require("./tasks")
local mapcli = require("./mapcli")
local mapmodel = require("./mapmodel")
local signals = require("./signals")
local nav = require("./nav")

export type ChangeRow = {
    change: cli.Change,
    artifacts: { cli.Artifact },
    files: { string },
    tasks: tasks.TasksInfo,
    tasks_text: string,
}

export type Analysis = {
    error: string?, -- set when a CLI call failed; then sections and signals are empty
    has_specs: boolean,
    sections: { mapmodel.Section }, -- already ordered with mapmodel.order
    signals: { signals.Signal },
}

export type State = {
    root: string?,
    start: string,
    rows: { ChangeRow },
    specs: { cli.Spec },
    open_path: string?,
    bin: string?,
    bin_tried: { string },
    error: { command: string, status: number, message: string }?,
    last_ok: number?,
    flash_until: number,
    stopped: boolean,
    nav: nav.Nav,
    fingerprint: string,
    capability: string?,
    rail_collapsed: boolean, -- the rail shows only the Conspectus mark; default false
    spec_cache: { [string]: { mapcli.Requirement } },
    spec_text_cache: { [string]: string },
    analysis: { [string]: Analysis },
    folded: { [string]: { [string]: boolean } },
    busy: boolean,
    generation: number,
    _schedule_tick: number?,
    restore: string?,
    cursor: number?,
    openspec_version: { [string]: number }?, -- parsed {major=, minor=, patch=} from `openspec --version`
    openspec_version_raw: string?, -- raw `openspec --version` output
    openspec_too_old: boolean, -- true when installed OpenSpec is below the supported minimum
    tern_version: { [string]: number }?, -- parsed {major=, minor=, patch=} from Tern version detection
    tern_version_raw: string?, -- raw Tern version output
}

return {}
