-- General: tj269__taohuang (陶璜)  Skill: tj269__zhijue (制绝)
-- adapted from tenyear/tenyear_huicui/skills/zhijuet.lua
local zhijue = fk.CreateSkill {
  name = "tj269__zhijue",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj269__zhijue"] = "制绝",
  [":tj269__zhijue"] = "锁定技，你计算与其他角色的距离-2。当你造成伤害后，若你的手牌数小于体力上限，你将手牌摸至体力上限且此技能失效直到回合结束。",

}

zhijue:addEffect(fk.Damage, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhijue.name) and
      player:getHandcardNum() < player.maxHp
  end,
  on_use = function(self, event, target, player, data)
    player.room:invalidateSkill(player, zhijue.name, "-turn")
    if player:getHandcardNum() < player.maxHp then
      player:drawCards(player.maxHp - player:getHandcardNum(), zhijue.name)
    end
  end,
})

zhijue:addEffect("distance", {
  correct_func = function(self, from, to)
    if from:hasSkill(zhijue.name) then
      return -2
    end
  end,
})

return zhijue
