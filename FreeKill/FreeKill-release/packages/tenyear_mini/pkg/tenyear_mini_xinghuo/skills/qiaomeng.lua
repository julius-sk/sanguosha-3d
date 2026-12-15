
local qiaomeng = fk.CreateSkill {
  name = "ty_m__qiaomeng",
}

Fk:loadTranslationTable{
  ["ty_m__qiaomeng"] = "趫猛",
  [":ty_m__qiaomeng"] = "当你使用黑色【杀】指定唯一目标后，你可以弃置目标角色装备区里的一张牌，若此牌为坐骑牌，你改为获得之。",

  ["#ty_m__qiaomeng-invoke"] = "趫猛：你可以弃置 %dest 一张装备，若为坐骑你获得之",

  ["$ty_m__qiaomeng1"] = "",
  ["$ty_m__qiaomeng2"] = "",
}

qiaomeng:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qiaomeng.name) and
      data.card.trueName == "slash" and data.card.color == Card.Black and
      data:isOnlyTarget(data.to) and #data.to:getCardIds("e") > 0
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = qiaomeng.name,
      prompt = "#ty_m__qiaomeng-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = data.to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = room:askToChooseCard(player, {
      target = data.to,
      flag = "e",
      skill_name = qiaomeng.name,
    })
    room:throwCard(id, qiaomeng.name, data.to, player)
    if player.dead then return end
    local card = Fk:getCardById(id)
    if (card.sub_type == Card.SubtypeOffensiveRide or card.sub_type == Card.SubtypeDefensiveRide) and
      table.contains(room.discard_pile, id) then
      room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonJustMove, qiaomeng.name, nil, true, player)
    end
  end,
})

return qiaomeng
