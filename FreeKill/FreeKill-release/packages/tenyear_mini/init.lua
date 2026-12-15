
local tenyear_mini_standard = require "packages.tenyear_mini.pkg.tenyear_mini_standard"
local tenyear_mini_shzl = require "packages.tenyear_mini.pkg.tenyear_mini_shzl"
--local tenyear_mini_yj = require "packages.tenyear_mini.pkg.tenyear_mini_yj"
local tenyear_mini_xinghuo = require "packages.tenyear_mini.pkg.tenyear_mini_xinghuo"
local tenyear_mini_huicui = require "packages.tenyear_mini.pkg.tenyear_mini_huicui"

Fk:loadTranslationTable{ ["tenyear_mini"] = "十周年小程序" }

return {
  tenyear_mini_standard,
  tenyear_mini_shzl,
  --tenyear_mini_yj,
  tenyear_mini_xinghuo,
  tenyear_mini_huicui,
}
