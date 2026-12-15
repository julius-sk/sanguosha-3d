local luocai = fk.CreateSkill {
  name = "luocai",
}

Fk:loadTranslationTable{
  ["luocai"] = "罗材",
  [":luocai"] = "出牌阶段限一次，你可以亮出牌堆顶的三张牌，获得其中满足以下任一项的牌：<br />" ..
  "1.牌名中含有与你的任意“筑殿”牌名相同的字；<br />" ..
  "2.与你的任意“筑殿”牌点数相同。",

  ["#luocai_active"] = "罗材：你可亮出牌堆顶%arg张牌，获得其中满足条件的牌",

  ["$luocai1"] = "凡构屋之制，当以木为主。",
  ["$luocai2"] = "吾观世间工巧，无木则必不可行矣。",
}

---@param player ServerPlayer
---@param skillName string
local luocaiEffect = function (player, skillName)
  local room = player.room

  local luocaiUpdraded = #player:getPile("@[zhudian_pile]") > 4 and
    table.find(Fk:currentRoom().alive_players, function(p)
      return p:hasSkill("zhudian")
    end)
  local toDisplay = room:getNCards(luocaiUpdraded and 5 or 3)
  room:turnOverCardsFromDrawPile(player, toDisplay, skillName)
  room:delay(2000)

  local toObtain = table.filter(toDisplay, function(id)
    local card = Fk:getCardById(id)
    return table.find(player:getPile("@[zhudian_pile]"), function(zhudian)
      local zhudianCard = Fk:getCardById(zhudian)
      local nameDisplayed = Fk:translate(card.trueName, "zh_CN")
      for i = 1, #nameDisplayed do
        if Fk:translate(zhudianCard.trueName, "zh_CN"):find(nameDisplayed[1], 1, true) then
          return true
        end
      end

      return card.number == zhudianCard.number
    end) ~= nil
  end)

  if #toObtain > 0 then
    room:obtainCard(player, toObtain, true, fk.ReasonPrey, player, skillName)
  end

  room:cleanProcessingArea(toDisplay, skillName)
end

luocai:addEffect("active", {
  prompt = function (self, player)
    local luocaiUpdraded = #player:getPile("@[zhudian_pile]") > 4 and
      table.find(Fk:currentRoom().alive_players, function(p)
        return p:hasSkill("zhudian")
      end)
    return "#luocai_active:::" .. (luocaiUpdraded and 5 or 3)
  end,
  card_num = 0,
  target_num = 0,
  can_use = function (self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  on_use = function (self, room, effect)
    luocaiEffect(effect.from, luocai.name)
  end,
})

luocai:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    if
      not (
        target == player and
        player:hasSkill(luocai.name) and
        #player:getPile("@[zhudian_pile]") > 8 and
        table.find(Fk:currentRoom().alive_players, function(p)
          return p:hasSkill("zhudian")
        end)
      )
    then
      return false
    end

    local room = player.room
    local firstDamageId = player:getMark("luocai_damaged-round")
    if firstDamageId == 0 then
      room.logic:getActualDamageEvents(1, function (e)
        if e.data.to == player then
          firstDamageId = e.id
          room:setPlayerMark(player, "luocai_damaged-round", e.id)
          return true
        end
      end, Player.HistoryRound)
    end

    return firstDamageId == room.logic:getCurrentEvent().id
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(
      player,
      {
        skill_name = luocai.name,
        prompt = "#luocai_active:::" .. (#player:getPile("@[zhudian_pile]") > 4 and 5 or 3),
      }
    )
  end,
  on_use = function (self, event, target, player, data)
    luocaiEffect(player, luocai.name)
  end,
})

return luocai
