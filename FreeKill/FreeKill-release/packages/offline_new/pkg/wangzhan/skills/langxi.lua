
local langxi = fk.CreateSkill {
  name = "wzzz__langxi",
}

Fk:loadTranslationTable{
  ["wzzz__langxi"] = "狼袭",
  [":wzzz__langxi"] = "准备阶段，你可以选择一名体力不大于你的其他角色，并亮出牌堆顶的一张牌，若此牌点数为：<br>"..
  "6~9，你对造成1点伤害；10~K，你对造成2点伤害；5，你可以重复此流程。",

  ["#wzzz__langxi-choose"] = "狼袭：选择一名角色，亮出牌堆顶一张牌，根据点数执行效果",

  ["$wzzz__langxi1"] = "诸部听令，随我反攻长安！",
  ["$wzzz__langxi2"] = "袭以虎狼之势，破于须臾之间。",
}

langxi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(langxi.name) and player.phase == Player.Start and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return p.hp <= player.hp
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return p.hp <= player.hp
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#wzzz__langxi-choose",
      skill_name = langxi.name,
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
    local card = room:getNCards(1)
    room:turnOverCardsFromDrawPile(player, card, langxi.name)
    local n = Fk:getCardById(card[1]).number
    if n >= 6 and n <= 9 then
      room:damage({
        from = player,
        to = to,
        damage = 1,
        skillName = langxi.name,
      })
    elseif n >= 10 and n <= 13 then
      room:damage({
        from = player,
        to = to,
        damage = 2,
        skillName = langxi.name,
      })
    end
    room:cleanProcessingArea(card)
    if not player.dead and n == 5 then
      self:doCost(event, target, player, data)
    end
  end,
})

return langxi
