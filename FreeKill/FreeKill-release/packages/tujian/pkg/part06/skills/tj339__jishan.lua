-- General: tj339__qiliubei (起刘备)  Skill: tj339__jishan (积善)
-- adapted from jsrg/beginning/skills/jishan.lua
local jishan = fk.CreateSkill {
  name = "tj339__jishan",
}

Fk:loadTranslationTable{
  ["tj339__jishan"] = "积善",
  [":tj339__jishan"] = "每回合限一次，当一名角色受到伤害时，你可以失去1点体力并防止此伤害，然后你与其各摸一张牌；每回合限一次，当你造成伤害后，你可以令一名体力值最小且以此法被防止过伤害的角色回复1点体力。",

  ["#tj339__jishan-invoke"] = "积善：你可以失去1点体力防止 %dest 受到的伤害，并与其各摸一张牌",
  ["#tj339__jishan-choose"] = "积善：你可以令一名角色回复1点体力",

}

jishan:addEffect(fk.DamageInflicted, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jishan.name) and player:usedEffectTimes(self.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = jishan.name,
      prompt = "#tj339__jishan-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:preventDamage()
    room:addTableMarkIfNeed(player, "tj339__jishan_record", target.id)
    room:loseHp(player, 1, jishan.name)
    if not player.dead then
      player:drawCards(1, jishan.name)
    end
    if not target.dead then
      target:drawCards(1, jishan.name)
    end
  end,
})

jishan:addEffect(fk.Damage, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jishan.name) and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 and
      table.find(player.room.alive_players, function(to)
        return table.contains(player:getTableMark("tj339__jishan_record"), to.id) and to:isWounded() and
          table.every(player.room.alive_players, function(p)
            return p.hp >= to.hp
          end)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(to)
      return table.contains(player:getTableMark("tj339__jishan_record"), to.id) and to:isWounded() and
        table.every(room.alive_players, function(p)
          return p.hp >= to.hp
        end)
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj339__jishan-choose",
      skill_name = jishan.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = event:getCostData(self).tos[1],
      num = 1,
      recoverBy = player,
      skillName = jishan.name,
    }
  end,
})

-- 防伤：比较「失去1体力+双方各摸一张」与「这次伤害」的收益；体力只剩1时不替别人挡
jishan:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local player = ai.player
    local to = ai.room:getPlayerById(tonumber(((ai.data[2] or ""):split(":"))[3]))
    if not to or (to ~= player and player.hp <= 1) then return false end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.Damage, true)
    local dmg = e and e.data
    local cost = ai:getBenefitOfEvents(function(logic)
      logic:loseHp(player, 1, self.skill_name)
      logic:drawCards(player, 1, self.skill_name)
      logic:drawCards(to, 1, self.skill_name)
    end)
    local hurt = ai:getBenefitOfEvents(function(logic)
      logic:damage { from = dmg and dmg.from, to = to, damage = dmg and dmg.damage or 1,
        damageType = dmg and dmg.damageType or fk.NormalDamage, skillName = self.skill_name }
    end)
    return cost - hurt > 0
  end,
})
-- 造成伤害后：令友方回复
jishan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    return ai:askToChoosePlayers {
      targets = ai:getEnabledTargets(),
      cancelable = true, max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function(logic, p)
        logic:recover { who = p, num = 1, recoverBy = ai.player, skillName = self.skill_name }
      end,
    }
  end,
})

return jishan
