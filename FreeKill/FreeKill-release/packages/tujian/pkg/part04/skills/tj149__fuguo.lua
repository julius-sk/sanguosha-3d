-- General: tj149__dongyun (董允)  Skill: 辅国
-- 原创技能（无官方对应）

local fuguo = fk.CreateSkill {
  name = "tj149__fuguo",
}

Fk:loadTranslationTable{
  ["tj149__fuguo"] = "辅国",
  [":tj149__fuguo"] = "每轮限一次，其他角色的出牌阶段开始时，你可以交给其你的所有牌。若如此做，当其本回合造成伤害后，若其手牌数不小于你，你可以摸一张牌。",

  ["#tj149__fuguo-invoke"] = "辅国：是否将所有牌交给 %dest？本回合其造成伤害后，若其手牌数不小于你，你可以摸一张牌",
  ["#tj149__fuguo-draw"] = "辅国：是否摸一张牌？",
  ["@@tj149__fuguo-turn"] = "辅国",
}

fuguo:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(fuguo.name) and target.phase == Player.Play and not target.dead and
      not player:isNude() and player:usedSkillTimes(fuguo.name, Player.HistoryRound) == 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = fuguo.name,
      prompt = "#tj149__fuguo-invoke::" .. target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:moveCardTo(player:getCardIds("he"), Card.PlayerHand, target, fk.ReasonGive, fuguo.name, nil, false, player)
    if not player.dead and not target.dead then
      room:addTableMarkIfNeed(player, "tj149__fuguo-turn", target.id)
      room:setPlayerMark(target, "@@tj149__fuguo-turn", 1)
    end
  end,
})

fuguo:addEffect(fk.Damage, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target and not player.dead and table.contains(player:getTableMark("tj149__fuguo-turn"), target.id) and
      target:getHandcardNum() >= player:getHandcardNum()
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = fuguo.name,
      prompt = "#tj149__fuguo-draw",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, fuguo.name)
  end,
})

-- AI：摸牌总是摸；交出所有牌只给队友，且自己体力≥2、牌不多（≤4）时才给
fuguo:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt or prompt == "#tj149__fuguo-draw" then return true end
    local parts = prompt:split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    return to ~= nil and ai:isFriend(to) and ai.player.hp >= 2 and #ai.player:getCardIds("he") <= 4
  end,
})

return fuguo
