local wenji = fk.CreateSkill{
  name = "mini__wenji",
}

Fk:loadTranslationTable{
  ["mini__wenji"] = "问计",
  [":mini__wenji"] = "出牌阶段开始时，你可以令一名其他角色交给你一张牌，你于此阶段使用与该牌同名的牌不能被其他角色响应。",

  ["#mini__wenji-choose"] = "问计：你可以令一名其他角色交给你一张牌",
  ["#mini__wenji-give"] = "问计：请交给 %src 一张牌",
  ["@mini__wenji-phase"] = "问计",

  ["$mini__wenji1"] = "琦愿洗耳恭听！",
  ["$mini__wenji2"] = "先生不说，那就是害了我性命！",
}

wenji:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wenji.name) and player.phase == Player.Play and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p:isNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:isNude()
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = wenji.name,
      prompt = "#mini__wenji-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = room:askToCards(to, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = wenji.name,
      prompt = "#mini__wenji-give:"..player.id,
      cancelable = false,
    })
    room:addTableMarkIfNeed(player, "@mini__wenji-phase", Fk:getCardById(cards[1]).trueName)
    room:obtainCard(player, cards, false, fk.ReasonGive, to, wenji.name)
  end,
})

wenji:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("@mini__wenji-phase"), data.card.trueName)
  end,
  on_use = function(self, event, target, player, data)
    data:setDisresponsive(player.room:getOtherPlayers(player, false))
  end,
})

return wenji
