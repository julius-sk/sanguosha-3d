local liuli = fk.CreateSkill{
  name = "ty_m__liuli",
}

Fk:loadTranslationTable{
  ["ty_m__liuli"] = "流离",
  [":ty_m__liuli"] = "当你成为【杀】或单目标伤害锦囊牌的目标时，你可以弃置一张牌并选择你攻击范围内的一名其他角色（不能是此牌使用者），"..
  "将此牌转移给该角色。",

  ["#ty_m__liuli-choose"] = "流离：你可以弃置一张牌，将此%arg转移给一名角色",

  ["$ty_m__liuli1"] = "",
  ["$ty_m__liuli2"] = "",
}

liuli:addEffect(fk.TargetConfirming, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(liuli.name) and
      not data.cancelled and
      (data.card.trueName == "slash" or (data.card:isCommonTrick() and data.card.is_damage_card and data:isOnlyTarget(player))) and
      table.find(player.room.alive_players, function (p)
        return player:inMyAttackRange(p) and p ~= data.from and not data.from:isProhibited(p, data.card)
      end) and
      not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
      return player:inMyAttackRange(p) and p ~= data.from and not data.from:isProhibited(p, data.card)
    end)
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_num = 1,
      max_num = 1,
      min_card_num = 1,
      max_card_num = 1,
      targets = targets,
      pattern = ".",
      skill_name = liuli.name,
      prompt = "#ty_m__liuli-choose:::"..data.card:toLogString(),
      cancelable = true,
      will_throw = true,
    })
    if #tos > 0 and #cards > 0 then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:throwCard(event:getCostData(self).cards, liuli.name, player, player)
    if data:cancelCurrentTarget() then
      data:addTarget(to)
    end
  end,
})

return liuli
