
local daiyan = fk.CreateSkill {
  name = "ty_m__daiyan"
}

Fk:loadTranslationTable{
  ["ty_m__daiyan"] = "怠宴",
  [":ty_m__daiyan"] = "结束阶段，你可以令一名其他角色从牌堆中获得一张<font color='red'>♥</font>基本牌。",

  ["#ty_m__daiyan-choose"] = "怠宴：令一名其他角色获得一张<font color='red'>♥</font>基本牌",

  ["$ty_m__daiyan1"] = "汝可于宫中多留几日无妨。",
  ["$ty_m__daiyan2"] = "胡氏受屈，吾亦心不安。",
}

daiyan:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(daiyan.name) and player.phase == Player.Finish and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      skill_name = daiyan.name,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      prompt = "#ty_m__daiyan-choose",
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
    local card = room:getCardsFromPileByRule(".|.|heart|.|.|basic")
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, to, fk.ReasonJustMove, daiyan.name, nil, false, to)
    end
  end,
})
return daiyan
