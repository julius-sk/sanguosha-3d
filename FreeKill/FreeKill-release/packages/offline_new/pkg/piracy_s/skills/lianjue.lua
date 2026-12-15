
local lianjue = fk.CreateSkill{
  name = "ofl__lianjue",
}

Fk:loadTranslationTable{
  ["ofl__lianjue"] = "链绝",
  [":ofl__lianjue"] = "当一名角色使用【铁索连环】时，你可以重新指定该牌的目标。你的属性【杀】不能被响应。",

  ["#ofl__lianjue-choose"] = "链绝：你可以为 %dest 使用的【铁索连环】重新指定目标",
}

lianjue:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(lianjue.name) and
      data.card.name == "iron_chain"
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(false), function (p)
      return not data.from:isProhibited(p, data.card)
    end)
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = data.card:getSkill(data.from):getMinTargetNum(data.from),
      max_num = data.card:getSkill(data.from):getMaxCardNum(data.from),
      skill_name = lianjue.name,
      prompt = "#ofl__lianjue-choose::"..data.from.id,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data.tos = event:getCostData(self).tos
  end,
})

lianjue:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lianjue.name) and
      data.card.trueName == "slash" and data.card.damage_type ~= fk.NormalDamage
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:setDisresponsive()
  end,
})

return lianjue
