-- SPDX-License-Identifier: GPL-3.0-or-later
--
-- sgs4v4: a custom 4v4 identity game mode ("4v4 身份战") for FreeKill.
-- See README.md for the rules as implemented.

local extension = Package:new("sgs4v4", Package.SpecialPack)
extension.extensionName = "sgs4v4"

-- Work around a packaging problem of the stand-alone v0.5.25 client (see the
-- file for details). Delete this line if you do not want the shim.
dofile "packages/sgs4v4/compat_freekill_core.lua"

dofile "packages/sgs4v4/i18n/zh_CN.lua"
dofile "packages/sgs4v4/i18n/en_US.lua"

extension:loadSkillSkels{ require "packages.sgs4v4.skills.sgs4v4_rule" }
extension:addGameMode(require "packages.sgs4v4.mode")

return extension
