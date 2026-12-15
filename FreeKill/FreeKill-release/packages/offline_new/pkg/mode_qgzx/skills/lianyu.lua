
local lianyu = fk.CreateSkill {
  name = "lianyu",
}

Fk:loadTranslationTable{
  ["lianyu"] = "炼狱",
  [":lianyu"] = "结束阶段，你可以对所有其他角色造成1点火焰伤害。",

  ["#lianyu-invoke"] = "炼狱：你可以对所有其他角色造成1点火焰伤害",
}

lianyu:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lianyu.name) and player.phase == Player.Finish and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = lianyu.name,
      prompt = "#lianyu-invoke",
    }) then
      event:setCostData(self, { tos = room:getOtherPlayers(player) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        room:damage{
          from = player,
          to = p,
          damage = 1,
          damageType = fk.FireDamage,
          skillName = lianyu.name,
        }
      end
    end
  end,
})

lianyu:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    return ai:getBenefitOfEvents(function(logic)
      for _, p in ipairs(ai.room:getOtherPlayers(ai.player)) do
        logic:damage({
          from = ai.player,
          to = p,
          damage = 1,
          damageType = fk.FireDamage,
          skillName = self.skill_name,
        })
      end
    end) >= 0
  end,
})

return lianyu
