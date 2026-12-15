-- SPDX-License-Identifier: GPL-3.0-or-later

local modes = Package:new("ofl__gamemode", Package.SpecialPack)

modes:loadSkillSkelsByPath("./packages/offline_new/pkg/gamemodes/rule_skills")

modes:addGameMode(require "packages.offline_new.pkg.gamemodes.sgsh_mode")
modes:addGameMode(require "packages.offline_new.pkg.gamemodes.infernal_affairs")
modes:addGameMode(require "packages.offline_new.pkg.gamemodes.insanity_mode")
modes:addGameMode(require "packages.offline_new.pkg.gamemodes.loyal_traitor")
modes:addGameMode(require "packages.offline_new.pkg.gamemodes.tyrannical_mode")
modes:addGameMode(require "packages.offline_new.pkg.gamemodes.arrow_of_tactics")
modes:addGameMode(require "packages.offline_new.pkg.gamemodes.alliance_vs_landlord")
modes:addGameMode(require "packages.offline_new.pkg.gamemodes.each_scheming")

modes:addGameMode(require "packages.offline_new.pkg.gamemodes.ofl_taixu_mode")
modes:addGameMode(require "packages.offline_new.pkg.gamemodes.ofl_qugui_mode")

local ofl_other = require "packages.offline_new.pkg.ofl_other"
local wzzz = require "packages.offline_new.pkg.wangzhan"
local zhencang = require "packages.offline_new.pkg.zhencang"
local ofl_mou = require "packages.offline_new.pkg.ofl_mou"
local piracy_e = require "packages.offline_new.pkg.piracy_e"
local piracy_s = require "packages.offline_new.pkg.piracy_s"
local espionage_beta = require "packages.offline_new.pkg.espionage_beta"
local shzj = require "packages.offline_new.pkg.shzj"
local txhy = require "packages.offline_new.pkg.mode_txhy"
local qgzx = require "packages.offline_new.pkg.mode_qgzx"
local sxfy = require "packages.offline_new.pkg.sxfy"
local zcfy = require "packages.offline_new.pkg.zcfy"
local assassins = require "packages.offline_new.pkg.assassins"
local bgmdiy = require "packages.offline_new.pkg.bgmdiy"

local ofl_token = require "packages.offline_new.pkg.ofl_token"

Fk:loadTranslationTable {
  ["offline_new"] = "线下",
  ["ofl"] = "线下",
  ["ofl2"] = "线下",
  ["ofl3"] = "线下",
  ["ofl4"] = "线下",
  ["ofl5"] = "线下",
  ["ofl6"] = "线下",
  ["west"] = "西",
  ["ofl__gamemode"] = "线下游戏模式",
}

return {
  modes,

  ofl_other,
  wzzz,
  zhencang,
  ofl_mou,
  piracy_e,
  piracy_s,
  espionage_beta,
  shzj,
  txhy,
  qgzx,
  sxfy,
  zcfy,
  assassins,
  bgmdiy,

  ofl_token,
}
