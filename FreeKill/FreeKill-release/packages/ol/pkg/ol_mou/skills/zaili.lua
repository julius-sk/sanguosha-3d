
local zaili = fk.CreateSkill {
  name = "zaili",
  add_skills = { "#ThisTurnDiscardedRecorder" },
}

Fk:loadTranslationTable{
  ["zaili"] = "再砺",
  [":zaili"] = "每回合限一次，当本回合弃牌堆中【杀】的数量等于你已损失体力值时，你可以将这些牌交给一名角色，然后〖击虚〗视为未发动过。",

  ["#zaili-choose"] = "再砺：你可以将本回合弃牌堆中的【杀】交给一名角色",

  ["$zaili1"] = "",
  ["$zaili2"] = "",
}

local spec = {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(zaili.name) and
      player:usedSkillTimes(zaili.name, Player.HistoryTurn) == 0 and
      player:isWounded() and
      #table.filter(player.room:getBanner(MarkEnum.ThisTurnDiscarded) or {}, function(id)
        return Fk:getCardById(id).trueName == "slash"
      end) == player:getLostHp()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      skill_name = zaili.name,
      min_num = 1,
      max_num = 1,
      targets = room:getAlivePlayers(false),
      prompt = "#zaili-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = table.filter(room:getBanner(MarkEnum.ThisTurnDiscarded) or {}, function(id)
      return Fk:getCardById(id).trueName == "slash"
    end)
    room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, zaili.name, nil, false, player)
    player:clearSkillHistory("ol__jixu")
  end,
}

zaili:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(zaili.name) and
      player:usedSkillTimes(zaili.name, Player.HistoryTurn) == 0 and
      player:isWounded() and
      #table.filter(player.room:getBanner(MarkEnum.ThisTurnDiscarded) or {}, function(id)
        return Fk:getCardById(id).trueName == "slash"
      end) == player:getLostHp() then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          return true
        end
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

zaili:addEffect(fk.HpChanged, spec)
zaili:addEffect(fk.MaxHpChanged, spec)

return zaili
