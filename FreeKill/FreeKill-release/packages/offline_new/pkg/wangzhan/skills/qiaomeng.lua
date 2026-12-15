
local qiaomeng = fk.CreateSkill {
  name = "wzzz__qiaomeng",
}

Fk:loadTranslationTable{
  ["wzzz__qiaomeng"] = "趫猛",
  [":wzzz__qiaomeng"] = "当你使用黑色牌指定其他角色为目标后，你可以弃置其中一名目标角色一张牌，若弃置的牌为："..
  "武器牌，此牌不能被响应；坐骑牌，你获得之。",

  ["#wzzz__qiaomeng-choose"] = "趫猛：弃置一名目标角色一张牌，若为武器则不可响应，若为坐骑你获得之",

  ["$wzzz__qiaomeng1"] = "驰骋疆场，张弓搭箭，以射敌酋！",
  ["$wzzz__qiaomeng2"] = "纵横草原，拔剑擎枪，直取寇首！",
}

qiaomeng:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qiaomeng.name) and
      data.card.color == Card.Black and data.firstTarget and
      table.find(data.use.tos, function(p)
        return p ~= player and not p:isNude()
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(data.use.tos, function(p)
      return p ~= player and not p:isNude()
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#wzzz__qiaomeng-choose",
      skill_name = qiaomeng.name,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local id = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = qiaomeng.name,
    })
    room:throwCard(id, qiaomeng.name, to, player)
    if player.dead then return end
    local card = Fk:getCardById(id)
    if card.sub_type == Card.SubtypeWeapon then
      data:setDisresponsive()
    elseif card.sub_type == Card.SubtypeOffensiveRide or card.sub_type == Card.SubtypeDefensiveRide then
      if table.contains(room.discard_pile, id) then
        room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonJustMove, qiaomeng.name, nil, true, player)
      end
    end
  end,
})

return qiaomeng
