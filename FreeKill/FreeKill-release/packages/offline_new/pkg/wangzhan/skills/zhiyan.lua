
local zhiyan = fk.CreateSkill {
  name = "wzzz__zhiyan",
}

Fk:loadTranslationTable{
  ["wzzz__zhiyan"] = "直言",
  [":wzzz__zhiyan"] = "结束阶段，你可以令一名角色摸一张牌并展示之，若此牌为：装备牌，则其使用之并回复1点体力；"..
  "非装备牌，若其体力值不等于你，则其失去1点体力。",

  ["#wzzz__zhiyan-choose"] = "直言：你可以令一名角色摸一张牌并展示之，根据类别执行效果",

  ["$wzzz__zhiyan1"] = "尔降虏，何敢与吾君齐马首乎！",
  ["$wzzz__zhiyan2"] = "当闭反开，当开反闭，匹夫何故反复？",
}

zhiyan:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhiyan.name) and player.phase == Player.Finish
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      skill_name = zhiyan.name,
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      prompt = "#wzzz__zhiyan-choose",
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
    local cards = to:drawCards(1, zhiyan.name)
    if #cards == 0 then return end
    local id = cards[1]
    if not table.contains(to:getCardIds("h"), id) then return end
    to:showCards(id)
    local card = Fk:getCardById(id)
    if card.type == Card.TypeEquip then
      if not table.contains(to:getCardIds("h"), id) or to.dead then return end
      if to:canUseTo(card, to) then
        room:useCard{
          from = to,
          tos = { to },
          card = card,
        }
        if not to.dead then
          room:recover{
            who = to,
            num = 1,
            recoverBy = player,
            skillName = zhiyan.name,
          }
        end
      end
    elseif not to.dead and to.hp ~= player.hp then
      room:loseHp(to, 1, zhiyan.name, player)
    end
  end,
})

return zhiyan
