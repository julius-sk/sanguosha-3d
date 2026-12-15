
local zhenjing = fk.CreateSkill {
  name = "zhenjing",
}

Fk:loadTranslationTable{
  ["zhenjing"] = "镇荆",
  [":zhenjing"] = "每回合限一次，其他角色于其出牌阶段内使用【杀】结算后，若你不是目标，你可以交给其至多三张牌，然后选择一项："..
  "1.本回合其可以将这些牌当一张普通锦囊牌使用；2.本回合其使用这些牌同花色的牌时失去1点体力；3.本回合防止其使用这些牌同牌名的牌造成的伤害。",

  ["#zhenjing-invoke"] = "镇荆：你可以交给 %dest 至多三张牌，然后选择一项",
  ["#zhenjing-choice"] = "镇荆：选择令 %dest 本回合执行的一项",
  ["zhenjing_use"] = "可以将这些牌当一张普通锦囊牌使用",
  ["zhenjing_losehp"] = "使用同花色牌时失去1点体力",
  ["zhenjing_prevent"] = "防止其使用同名牌造成的伤害",
  ["@@zhenjing_use-turn"] = "镇荆1",
  ["@@zhenjing_losehp-turn"] = "镇荆2",
  ["@@zhenjing_prevent-turn"] = "镇荆3",

  ["$zhenjing1"] = "",
  ["$zhenjing2"] = "",
}

zhenjing:addEffect(fk.CardUseFinished, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(zhenjing.name) and
      target.phase == Player.Play and data.card.trueName == "slash" and
      not table.contains(data.tos, player) and player:usedSkillTimes(zhenjing.name, Player.HistoryTurn) == 0 and
      not player:isNude() and not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 3,
      skill_name = zhenjing.name,
      include_equip = true,
      cancelable = true,
      prompt = "#zhenjing-invoke::" .. target.id,
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { target }, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    local dat = table.map(cards, function (id)
      return Fk:getCardById(id)
    end)
    room:moveCardTo(cards, Card.PlayerHand, target, fk.ReasonGive, zhenjing.name, nil, false, player)
    if player.dead or target.dead then return end
    local choice = room:askToChoice(player, {
      choices = { "zhenjing_use", "zhenjing_losehp", "zhenjing_prevent" },
      skill_name = zhenjing.name,
      prompt = "#zhenjing-choice::"..target.id,
    })
    local mark = target:getTableMark("@@"..choice.."-turn")
    if choice == "zhenjing_use" then
      table.insertTable(mark, cards)
      room:handleAddLoseSkills(target, "zhenjing_viewas&", nil, false, true)
      room.logic:getCurrentEvent():findParent(GameEvent.Turn):addCleaner(function()
        room:handleAddLoseSkills(target, "-zhenjing_viewas&", nil, false, true)
      end)
    else
      table.insertTable(mark, dat)
    end
    room:setPlayerMark(target, "@@"..choice.."-turn", mark)
  end,
})

zhenjing:addEffect(fk.CardUsing, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and
      table.find(player:getTableMark("@@zhenjing_losehp-turn"), function (card)
        return card.suit == data.card.suit
      end)
  end,
  on_use = function(self, event, target, player, data)
    player.room:loseHp(player, 1, zhenjing.name)
  end,
})

zhenjing:addEffect(fk.DetermineDamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.card and
      table.find(player:getTableMark("@@zhenjing_prevent-turn"), function (card)
        return card.trueName == data.card.trueName
      end)
  end,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
  end,
})

return zhenjing
