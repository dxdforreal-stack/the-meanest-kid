--!strict

local ProjectInfo = require("../src/shared/ProjectInfo")

assert(ProjectInfo.name == "The Meanest Kid", "unexpected project name")
assert(table.isfrozen(ProjectInfo), "project info should be immutable")

print("PASS: ProjectInfo loads with the expected name and is immutable")
