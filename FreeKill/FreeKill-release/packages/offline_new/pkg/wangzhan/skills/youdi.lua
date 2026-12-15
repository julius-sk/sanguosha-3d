
local youdi = fk.CreateSkill {
  name = "wzzz__youdi",
}

Fk:loadTranslationTable{
  ["wzzz__youdi"] = "诱敌",
  [":wzzz__youdi"] = "结束阶段，你可以令一名其他角色弃置你的一张手牌，你依次执行满足条件的选项："..
  "1.若此牌不为【杀】，你获得其一张牌；2.若此牌不为黑色，则你摸一张牌；若两项均满足，则你增加1点体力上限（至多增加至5）。",

  ["#wzzz__youdi-choose"] = "诱敌：令一名角色弃置你一张手牌，根据弃置的牌执行效果",

  ["$wzzz__youdi1"] = "",
  ["$wzzz__youdi2"] = "",
}

youdi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(youdi.name) and player.phase == Player.Finish and
      not player:isKongcheng() and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      skill_name = youdi.name,
      min_num = 1,
      max_num = 1,
      targets = player.room:getOtherPlayers(player, false),
      prompt = "#wzzz__youdi-choose",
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
    local card = room:askToChooseCard(to, {
      target = player,
      flag = "h",
      skill_name = youdi.name,
    })
    card = Fk:getCardById(card)
    local yes1, yes2 = card.trueName ~= "slash", card.color ~= Card.Black
    room:throwCard(card, youdi.name, player, to)
    if player.dead then return end
    if yes1 and not to:isNude() then
      local card2 = room:askToChooseCard(player, {
        target = to,
        flag = "he",
        skill_name = youdi.name,
      })
      room:obtainCard(player, card2, false, fk.ReasonPrey, player, youdi.name)
    end
    if not player.dead and yes2 then
      player:drawCards(1, youdi.name)
    end
    if not player.dead and yes1 and yes2 and player.maxHp < 5 then
      room:changeMaxHp(player, 1)
    end
  end,
})

return youdi
