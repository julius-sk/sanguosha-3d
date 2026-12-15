
local shenjih = fk.CreateSkill {
  name = "shenjih",
}

Fk:loadTranslationTable{
  ["shenjih"] = "神机",
  [":shenjih"] = "每回合限一次，以你为唯一目标的黑色牌结算后，你可以将场上一张装备牌当未以此法使用过的延时锦囊牌使用（均使用过后重置）；"..
  "此类锦囊牌在判定区内同时拥有被转化的装备牌的效果。",

  ["#shenjih-use"] = "神机：你可以将场上一张装备牌当延时锦囊牌使用",
}

shenjih:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shenjih.name) and
      player:usedSkillTimes(shenjih.name, Player.HistoryTurn) == 0 and
      data.card.color == Card.Black and data:isOnlyTarget(player) and
      table.find(player.room.alive_players, function (p)
        return table.find(p:getCardIds("e"), function (id)
          return #player:getViewAsCardNames(shenjih.name, Fk:getAllCardNames("d"), { id }, player:getTableMark(shenjih.name)) > 0
        end) ~= nil
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, p in ipairs(room:getAlivePlayers()) do
      table.insertTable(cards, p:getCardIds("e"))
    end
    local use = room:askToUseVirtualCard(player, {
      name = player:getViewAsCardNames(shenjih.name, Fk:getAllCardNames("d"), {}, player:getTableMark(shenjih.name)),
      skill_name = shenjih.name,
      prompt = "#shenjih-use",
      cancelable = true,
      card_filter = {
        n = 1,
        cards = cards,
      },
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local use = event:getCostData(self).extra_data
    room:addTableMark(player, shenjih.name, use.card.name)
    if #player:getTableMark(shenjih.name) == #Fk:getAllCardNames("d") then
      room:setPlayerMark(player, shenjih.name, 0)
    end
    room:useCard(use)
  end,
})

shenjih:addEffect("filter", {
  skill_filter = function (self, player)
    if #player:getCardIds("j") > 0 then
      local skills = {}
      for _, id in ipairs(player:getCardIds("j")) do
        if table.contains((player:getVirtualEquip(id) or {}).skillNames or {}, shenjih.name) then
          local card = Fk:getCardById(id, true)
          ---@cast card EquipCard
          if card.type == Card.TypeEquip then
            table.insertTable(skills, card:getEquipSkills(player))
          end
        end
      end
      if #skills > 0 then
        return table.map(skills, function (s)
          return s.name
        end)
      end
    end
  end,
})

return shenjih
