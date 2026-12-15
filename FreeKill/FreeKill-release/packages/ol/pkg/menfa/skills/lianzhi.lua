
local lianzhi = fk.CreateSkill {
  name = "ol__lianzhi",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["ol__lianzhi"] = "连枝",
  [":ol__lianzhi"] = "转换技，你使用红色牌或锦囊牌后，阳：你可以令任意名目标角色从牌堆随机获得一张锦囊牌；"..
  "阴：你可以获得任意名目标角色各随机一张红色牌。",

  ["#ol__lianzhi-yang"] = "连枝：你可以令任意名目标角色各获得一张锦囊牌",
  ["#ol__lianzhi-yin"] = "连枝：你可以获得任意名目标角色各随机一张红色牌",

  ["$ol__lianzhi1"] = "",
  ["$ol__lianzhi2"] = "",
}

lianzhi:addEffect(fk.CardUseFinished, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(lianzhi.name) and
      (data.card.color == Card.Red or data.card.type == Card.TypeTrick) then
      if player:getSwitchSkillState(lianzhi.name) == fk.SwitchYang then
        return table.find(data.tos, function(p)
          return not p.dead
        end)
      else
        return table.find(data.tos, function(p)
          return not p:isNude()
        end)
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.simpleClone(data.tos)
    if player:getSwitchSkillState(lianzhi.name) == fk.SwitchYin then
      targets = table.filter(targets, function(p)
        return not p:isNude()
      end)
    end
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = #targets,
      prompt = "#ol__lianzhi-"..player:getSwitchSkillState(lianzhi.name, false, true),
      skill_name = lianzhi.name,
      cancelable = true
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    if player:currentSwitchState() == fk.SwitchYang then
      for _, p in ipairs(tos) do
        if not p.dead then
          local cards = room:getCardsFromPileByRule(".|.|.|.|.|trick")
          if #cards > 0 then
            room:moveCardTo(cards, Card.PlayerHand, p, fk.ReasonJustMove, lianzhi.name, nil, false, p)
          end
        end
      end
    else
      for _, p in ipairs(tos) do
        if not p.dead then
          local cards = table.filter(p:getCardIds("he"), function (id)
            return Fk:getCardById(id).color == Card.Red
          end)
          if #cards > 0 then
            room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, player, fk.ReasonPrey, lianzhi.name, nil, false, player)
            if player.dead then return end
          end
        end
      end
    end
  end,
})

return lianzhi
