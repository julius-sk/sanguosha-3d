-- General: tj162__pengyang (彭羕)  Skill: tj162__cunmu (寸目)
-- adapted from shzl/shadow/skills/cunmu.lua
local cunmu = fk.CreateSkill {
  name = "tj162__cunmu",
  tags = {Skill.Compulsory},
}

Fk:loadTranslationTable{
  ["tj162__cunmu"] = "寸目",
  [":tj162__cunmu"] = "锁定技，当你摸牌时，改为从牌堆底摸牌。",

}

cunmu:addEffect(fk.BeforeDrawCard, {
  anim_type = "negative",
  on_use = function(self, event, target, player, data)
    data.fromPlace = "bottom"
  end,
})

return cunmu
