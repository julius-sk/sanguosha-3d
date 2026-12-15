-- General: tj173__liutan (柳婒)  Skill: tj173__chixing (迟行)
-- original
local skill = fk.CreateSkill {
  name = "tj173__chixing",
}

Fk:loadTranslationTable{
  ["tj173__chixing"] = "迟行",
  [":tj173__chixing"] = "一名角色的出牌阶段结束时，若此阶段有【杀】进入过弃牌堆，你可以摸等量的牌，然后若其中有【杀】，你可以使用其中一张。",

  ["#tj173__chixing-invoke"] = "迟行：你可以摸%arg张牌，然后可以使用其中一张【杀】",
  ["#tj173__chixing-use"] = "迟行：你可以使用其中一张【杀】",
}

skill:addEffect(fk.EventPhaseEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(skill.name) or target.phase ~= Player.Play then return end
    local n = 0
    player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
      for _, move in ipairs(e.data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if Fk:getCardById(info.cardId).trueName == "slash" then
              n = n + 1
            end
          end
        end
      end
      return false
    end, Player.HistoryPhase)
    if n > 0 then
      event:setCostData(self, { choice = n })
      return true
    end
  end,
  on_cost = function(self, event, target, player, data)
    local n = event:getCostData(self).choice
    if player.room:askToSkillInvoke(player, {
      skill_name = skill.name,
      prompt = "#tj173__chixing-invoke:::" .. n,
    }) then
      event:setCostData(self, { choice = n })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).choice
    local cards = player:drawCards(n, skill.name)
    if player.dead then return end
    cards = table.filter(cards, function(id)
      return table.contains(player:getCardIds("h"), id) and Fk:getCardById(id).trueName == "slash"
    end)
    if #cards == 0 then return end
    room:askToUseRealCard(player, {
      pattern = cards,
      skill_name = skill.name,
      prompt = "#tj173__chixing-use",
      cancelable = true,
      extra_data = { bypass_times = true, extraUse = true },
    })
  end,
})

-- AI: drawing is pure gain; the follow-up slash is chosen by userealcard_skill's own AI
skill:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return skill
