--!strict
-- Runs one worker per id, at most `limit` at a time (design A4). done runs exactly once: the
-- first error, or nil when every worker ended without error. Workers already started when one
-- fails are not cancelled; their results are simply dropped.
-- Contract: tests/concurrency_test.luau.

export type Worker = (id: string, done: (err: string?) -> ()) -> ()

local concurrency = {}

function concurrency.pool(ids: { string }, limit: number, worker: Worker, done: (err: string?) -> ())
    local total = #ids
    local next_i = 0
    local pending = 0
    local reported = false
    local function pump()
        if reported then
            return
        end
        while pending < limit and next_i < total and not reported do
            next_i += 1
            pending += 1
            worker(ids[next_i], function(err: string?)
                pending -= 1
                if err then
                    if not reported then
                        reported = true
                        done(err)
                    end
                    return
                end
                pump()
            end)
        end
        if not reported and next_i >= total and pending == 0 then
            reported = true
            done(nil)
        end
    end
    pump()
end

return concurrency
