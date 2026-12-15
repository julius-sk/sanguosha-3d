-- SPDX-License-Identifier: GPL-3.0-or-later
--
-- Compatibility shim for the stand-alone FreeKill v0.5.25 release.
--
-- NOT part of the 4v4 rules. The client UI of this release (file
-- LunarLtk/LtkLuaUtil.qml, line 51) loads its Lua helper with
--     require "packages.freekill-core.ltk.client.util"
-- i.e. it assumes the "freekill-core" package, which a client normally
-- downloads from an online server. On an offline / LAN-only install that
-- directory does not exist, the require fails, and every room (built-in
-- modes included) is covered by "Main/Error occured" dialogs.
--
-- The very same module ships with the release as ltk/client/util.lua, so we
-- register a lazy alias in Lua's preload table. Nothing on disk is changed.
-- The shim does nothing when packages/freekill-core exists.

local ALIAS = "packages.freekill-core.ltk.client.util"
local TARGET = "ltk.client.util"

if UsingNewCore or FileIO.isDir("packages/freekill-core") then return end
if type(debug) ~= "table" or type(debug.getregistry) ~= "function" then return end

local preload = debug.getregistry()._PRELOAD
if type(preload) ~= "table" or preload[ALIAS] then return end

preload[ALIAS] = function()
  return require(TARGET)
end
