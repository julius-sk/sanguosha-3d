-- SPDX-License-Identifier: GPL-3.0-or-later
-- Headless bootstrap: emulates the C++ host just enough to load the real
-- FreeKill Lua engine (lua/freekill.lua) plus the engine's own fake backend
-- (test/lua/lib/fake_backend.lua) inside a plain Lua 5.4 VM.
-- Loaded by the test scripts in this directory via luarun.py.

---@diagnostic disable: lowercase-global

local out = __host_write
print = function(...)
  local t = table.pack(...)
  for i = 1, t.n do t[i] = tostring(t[i]) end
  out(table.concat(t, "\t") .. "\n")
end

HostLog = { warnings = {}, criticals = {}, infos = {} }

fk = {}
fk.FK_VER = "0.5.25"
fk.qDebug = function() end
fk.qInfo = function(msg) table.insert(HostLog.infos, msg); if HostLog.echo_info then print("[I] " .. tostring(msg)) end end
fk.qWarning = function(msg) table.insert(HostLog.warnings, msg); print("[W] " .. tostring(msg)) end
fk.qCritical = function(msg) table.insert(HostLog.criticals, msg); print("[C] " .. tostring(msg)) end
fk.GetMicroSecond = function() return math.floor(os.clock() * 1000000) end
fk.GetDisabledPacks = function() return "[]" end
fk.QmlBackend_ls = __host_ls
fk.QmlBackend_isDir = __host_isdir
fk.QmlBackend_exists = __host_exists
fk.QmlBackend_pwd = __host_pwd
fk.QmlBackend_cd = __host_cd
fk.Player_Invalid = 0
fk.Player_Online = 1
fk.Player_Trust = 2
fk.Player_Run = 3
fk.Player_Leave = 4
fk.Player_Robot = 5
fk.Player_Offline = 6

-- freekill.lua sandboxes these; the engine's C++ tests keep copies under
-- these names, so do the same.
__package = package
__os = os
__io = io

HostLog.echo_info = true
-- Always run on the ROOT engine (lua/, ltk/ at the install root): that is what
-- FreeKill.exe 0.5.25 actually loads. packages/freekill-core is NOT used by the
-- exe (no .git, so its package manager ignores it). Earlier this file chdir'ed
-- into packages/freekill-core, so the tests silently ran on that copy instead.
local fk_root = __host_pwd()
print("[boot] engine: " .. fk_root .. "/lua + /ltk (root engine)")
dofile "lua/freekill.lua"
HostLog.echo_info = false

__package.path = __package.path .. ";" .. fk_root .. "/test/lua/lib/?.lua"
fk.os = __os
fk.io = __io

-- The scheduler prints a big banner at load time; silence it.
local real_print = print
print = function() end
require "fake_backend"
print = real_print

-- In a real server VM there is no ClientInstance, so the AI's emulated UI
-- never notifies anybody. The fake backend creates a client in this same VM;
-- keep the AI path behaving like on a real server.
do
  local Scene = require("ui_emu.base").Scene
  local orig = Scene.notifyUI
  Scene.notifyUI = function(self)
    if not self.parent.change then return nil end
    return orig(self)
  end
end
