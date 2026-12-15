local extension = Package:new("qsgs_gamemode")
extension.extensionName = "qsgs"

extension:loadSkillSkelsByPath("./packages/qsgs/pkg/gamemodes/skills")

extension:addGameMode(require "packages.qsgs.pkg.gamemodes.zombie_mode")
extension:addGameMode(require "packages.qsgs.pkg.gamemodes.impasse_fight")
extension:addGameMode(require "packages.qsgs.pkg.gamemodes.samemode")

Fk:loadTranslationTable {
  ["qsgs_gamemode"] = "神杀游戏模式",
}

local zombie = General:new(extension, "zombie", "god", 1)
zombie.hidden = true
zombie:addSkills { "paoxiao", "wansha", "zombie_xunmeng", "zombie_zaibian", "zombie_ganran" }
Fk:loadTranslationTable{
  ["zombie"] = "僵尸",
}

return extension
