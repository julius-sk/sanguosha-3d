-- Export one public replay. Run from army-web/:
--   python -B ../FreeKill/FreeKill-release/packages/sgs4v4/test/luarun.py bridge/export.lua [seed] [file name]
-- The file is written next to this script (default: seed 1, sample.json).
local DIR = debug.getinfo(1, "S").source:match("^@(.*[/\\])")
local R = dofile(DIR .. "replay.lua")
local seed = math.tointeger(tonumber(__args[1] or "1"))
local name = __args[2] or "sample.json"
assert(seed, "seed must be an integer")
assert(name:match("^[%w_%-]+%.json$"), "file name must be a plain *.json name")

local text = R.play(seed)
local f = assert(R.io.open(DIR .. name, "wb"))
f:write(text)
f:close()
print(("exported seed %d to bridge/%s (%d bytes)"):format(seed, name, #text))
return true
