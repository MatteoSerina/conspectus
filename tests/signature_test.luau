--!strict
local check = require("./support/check")
local fakefs = require("./support/fakefs")
local signature = require("../lib/signature")

local R = "/repo"

local function base(): { [string]: string }
    return {
        [R .. "/openspec/changes/add-x/proposal.md"] = "# Proposal",
        [R .. "/openspec/changes/add-x/tasks.md"] = "- [ ] 1.1 A\n- [ ] 1.2 B",
        [R .. "/openspec/specs/auth/spec.md"] = "# auth",
    }
end

check.test("the same files give the same signature", function()
    check.eq(signature.compute(R, fakefs.new(base())), signature.compute(R, fakefs.new(base())))
end)

check.test("ticking a task changes the signature", function()
    local after = base()
    after[R .. "/openspec/changes/add-x/tasks.md"] = "- [x] 1.1 A\n- [ ] 1.2 B"
    check.truthy(signature.compute(R, fakefs.new(base())) ~= signature.compute(R, fakefs.new(after)))
end)

check.test("a new change changes the signature", function()
    local after = base()
    after[R .. "/openspec/changes/fix-y/proposal.md"] = "# Proposal"
    check.truthy(signature.compute(R, fakefs.new(base())) ~= signature.compute(R, fakefs.new(after)))
end)

check.test("a new artifact file changes the signature", function()
    local after = base()
    after[R .. "/openspec/changes/add-x/design.md"] = "# Design"
    check.truthy(signature.compute(R, fakefs.new(base())) ~= signature.compute(R, fakefs.new(after)))
end)

check.test("a new spec changes the signature", function()
    local after = base()
    after[R .. "/openspec/specs/billing/spec.md"] = "# billing"
    check.truthy(signature.compute(R, fakefs.new(base())) ~= signature.compute(R, fakefs.new(after)))
end)

check.test("editing proposal.md does not change the signature", function()
    local after = base()
    after[R .. "/openspec/changes/add-x/proposal.md"] = "# Proposal, edited"
    check.eq(signature.compute(R, fakefs.new(base())), signature.compute(R, fakefs.new(after)))
end)

check.done("signature_test")
