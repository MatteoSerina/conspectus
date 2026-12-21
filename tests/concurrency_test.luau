--!strict
-- Contract tests for lib/concurrency.luau: the parallel CLI runner of host.luau (design A4).
local check = require("./support/check")
local concurrency = require("../lib/concurrency")

-- A fake worker: it queues its completion, so each test controls when the calls end.
local function make_runner()
	local calls: { string } = {}
	local queue: { { id: string, done: (err: string?) -> () } } = {}
	return {
		worker = function(id: string, done: (err: string?) -> ())
			table.insert(calls, id)
			table.insert(queue, { id = id, done = done })
		end,
		calls = calls,
		pending = function(): number
			return #queue
		end,
		-- Completes the oldest queued call.
		finish_one = function(err: string?)
			local job = table.remove(queue, 1)
			if job then
				job.done(err)
			end
		end,
	}
end

check.test("empty ids finish at once", function()
	local runner = make_runner()
	local dones: { string? } = {}
	concurrency.pool({}, 3, runner.worker, function(err)
		table.insert(dones, err)
	end)
	check.eq(dones, { nil })
	check.eq(#runner.calls, 0)
end)

check.test("at most limit at a time, then all", function()
	local runner = make_runner()
	local dones: { string? } = {}
	concurrency.pool({ "a", "b", "c", "d", "e" }, 3, runner.worker, function(err)
		table.insert(dones, err)
	end)
	check.eq(runner.calls, { "a", "b", "c" })
	runner.finish_one(nil)
	check.eq(runner.calls, { "a", "b", "c", "d" })
	runner.finish_one(nil)
	runner.finish_one(nil)
	runner.finish_one(nil)
	runner.finish_one(nil)
	check.eq(runner.calls, { "a", "b", "c", "d", "e" })
	check.eq(dones, { nil })
end)

check.test("the first error stops new launches and reports once", function()
	local runner = make_runner()
	local dones: { string? } = {}
	concurrency.pool({ "a", "b", "c", "d" }, 2, runner.worker, function(err)
		table.insert(dones, err)
	end)
	runner.finish_one("boom")
	check.eq(dones, { "boom" })
	check.eq(#runner.calls, 2)
	-- The already started call ends without a second report.
	runner.finish_one(nil)
	check.eq(dones, { "boom" })
end)

check.test("two errors report once", function()
	local runner = make_runner()
	local dones: { string? } = {}
	concurrency.pool({ "a", "b" }, 2, runner.worker, function(err)
		table.insert(dones, err)
	end)
	runner.finish_one("first")
	runner.finish_one("second")
	check.eq(dones, { "first" })
end)

check.test("a synchronous worker still reports once", function()
	local dones: { string? } = {}
	concurrency.pool({ "a", "b", "c" }, 3, function(_id: string, done: (err: string?) -> ())
		done(nil)
	end, function(err)
		table.insert(dones, err)
	end)
	check.eq(dones, { nil })
end)

check.done("concurrency_test")
