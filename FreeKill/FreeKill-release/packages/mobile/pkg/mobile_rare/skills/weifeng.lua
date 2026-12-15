
local weifeng = fk.CreateSkill {
  name = "weifeng",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["weifeng"] = "威风",
  [":weifeng"] = "转换技，你使用伤害牌指定目标后，你可以：阳，令任意名目标角色下次受到的伤害+1直至你下回合开始；阴，获得一名目标角色的一张牌。",

  ["#weifeng-yang"] = "威风：你可以令任意名目标角色下次受到的伤害+1，直至你下回合开始",
  ["#weifeng-yin"] = "威风：你可以获得一名目标角色的一张牌",
  ["@weifeng"] = "受到伤害+",
  ["#weifeng-prey"] = "威风：获得 %dest 一张牌",

  ["$weifeng1"] = "广散惧义，尽泄敌之斗志。",
  ["$weifeng2"] = "若尔等惧我，自当卷甲以降。",
}

weifeng:addEffect(fk.TargetSpecified, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(weifeng.name) and
      data.firstTarget and data.card.damage_type ~= nil then
      if player:getSwitchSkillState(weifeng.name) == fk.SwitchYang then
        return table.find(data.use.tos, function (p)
          return not p.dead
        end)
      else
        return table.find(data.use.tos, function (p)
          return not p:isNude()
        end)
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local status = player:getSwitchSkillState(weifeng.name, false, true)
    local targets = table.filter(data.use.tos, function(p)
      return not p.dead
    end)
    if status == "yin" then
      targets = table.filter(data.use.tos, function(p)
        return not p:isNude()
      end)
    end
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = status == "yin" and 1 or #targets,
      targets = targets,
      skill_name = weifeng.name,
      prompt = "#weifeng-"..status,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos, choice = status })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    if event:getCostData(self).choice == "yang" then
      for _, p in ipairs(tos) do
        room:addTableMark(p, weifeng.name, player)
        room:addPlayerMark(p, "@weifeng", 1)
      end
    else
      local to = tos[1]
      local id = room:askToChooseCard(player, {
        target = to,
        flag = "he",
        skill_name = weifeng.name,
        prompt = "#weifeng-prey::"..to.id
      })
      if not table.contains(player:getCardIds("h"), id) then
        room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, weifeng.name, nil, false, player)
      end
    end
  end,
})

weifeng:addEffect(fk.DamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@weifeng") > 0
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(player:getMark("@weifeng"))
    player.room:setPlayerMark(player, "@weifeng", 0)
  end,
})

weifeng:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room.alive_players) do
      while room:removeTableMark(p, weifeng.name, player) do
        room:removePlayerMark(p, "@weifeng", 1)
      end
    end
  end,
})

return weifeng
