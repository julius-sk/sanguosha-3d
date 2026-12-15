
local jingxun = fk.CreateSkill {
  name = "jingxun",
}

Fk:loadTranslationTable{
  ["jingxun"] = "竞殉",
  [":jingxun"] = "每回合限一次，当有角色受到致命伤害时，你可以防止此伤害并与一名其他角色拼点，"..
  "赢的角色受到等量的伤害。若没有角色因此进入濒死状态，你与拼点角色各摸X张牌（X为你的体力值）。",

  ["#jingxun-choose"] = "竞殉：你可以防止 %dest 受到的致命伤害，与一名角色拼点，赢者受到等量伤害",

  ["$jingxun1"] = "",
  ["$jingxun2"] = "",
}

jingxun:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jingxun.name) and
      data.damage >= target.hp + target.shield and
      not player:isKongcheng() and player:usedSkillTimes(jingxun.name, Player.HistoryTurn) == 0 and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return player:canPindian(p)
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(player.room:getOtherPlayers(player, false), function(p)
      return player:canPindian(p)
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = jingxun.name,
      prompt = "#jingxun-choose::"..target.id,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = data.damage
    data:preventDamage()
    local to = event:getCostData(self).tos[1]
    local pindian = player:pindian({ to }, jingxun.name)
    local winner = pindian.results[to].winner
    if winner and not winner.dead then
      room:damage {
        to = winner,
        damage = n,
        skillName = jingxun.name,
      }
    end
    local effect_event = room.logic:getCurrentEvent():findParent(GameEvent.SkillEffect, true)
    if not (effect_event and (effect_event.data.extra_data or {}).jingxun) then
      n = player.hp
      if n < 1 then return end
      if not player.dead then
        player:drawCards(n, jingxun.name)
      end
      if not to.dead then
        to:drawCards(n, jingxun.name)
      end
    end
  end,
})

jingxun:addEffect(fk.EnterDying, {
  can_refresh = function(self, event, target, player, data)
    return data.damage and data.damage.skillName == jingxun.name and data.damage.to == player
  end,
  on_refresh = function(self, event, target, player, data)
    local effect_event = player.room.logic:getCurrentEvent():findParent(GameEvent.SkillEffect)
    if effect_event then
      effect_event.data.extra_data = effect_event.data.extra_data or {}
      effect_event.data.extra_data.jingxun = true
    end
  end,
})

return jingxun
