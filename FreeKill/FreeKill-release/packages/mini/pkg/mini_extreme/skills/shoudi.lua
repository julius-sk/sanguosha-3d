local shoudi = fk.CreateSkill {
  name = "mini__shoudi",
}

Fk:loadTranslationTable {
  ["mini__shoudi"] = "狩敌",
  [":mini__shoudi"] = "每回合限一次，你可以将一张<font color='red'>♦</font>牌当无距离和次数限制的【杀】使用。" ..
  "你使用的【杀】可以额外指定至多X个本回合未以此法指定过的目标，此【杀】结算结束后，" ..
  "若对所有目标均造成过伤害，你摸X张牌（X为场上体力值不大于你的角色数，且至多为4）。",

  ["#mini__shoudi"] = "狩敌：将一张<font color='red'>♦</font>牌当无距离次数限制的【杀】使用",
  ["#mini__shoudi-choose"] = "狩敌：你可以为此【杀】额外指定至多%arg个目标",

  ["$mini__shoudi1"] = "这天下，都将是西凉铁骑的猎场！",
  ["$mini__shoudi2"] = "破阵杀贼，亦如狩兔射雉耳。",
}

shoudi:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#mini__shoudi",
  pattern = "slash",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|diamond",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    return Fk:cloneCard("slash", nil, nil, shoudi.name, cards)
  end,
  before_use = function (self, player, use)
    use.extraUse = true
  end,
  enabled_at_play = function(self, player)
    return player:usedEffectTimes(shoudi.name) == 0
  end,
  enabled_at_response = function(self, player, response)
    return player:usedEffectTimes(shoudi.name) == 0 and not response
  end,
})

shoudi:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card, to)
    return card and table.contains(card.skillNames, shoudi.name)
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, shoudi.name)
  end,
})

shoudi:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shoudi.name) and
      data.card.trueName == "slash" and
      table.find(data:getExtraTargets(), function(p)
        return not table.contains(player:getTableMark("mini__shoudi-turn"), p)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(data:getExtraTargets(), function(p)
      return not table.contains(player:getTableMark("mini__shoudi-turn"), p)
    end)
    local num = math.min(#table.filter(room.alive_players, function(p)
      return p.hp <= player.hp
    end), 4)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = num,
      targets = targets,
      skill_name = shoudi.name,
      prompt = "#mini__shoudi-choose:::" .. num,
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
    local mark = player:getTableMark("mini__shoudi-turn")
    data:addTarget(tos)
    table.insertTableIfNeed(mark, tos)
    room:setPlayerMark(player, "mini__shoudi-turn", mark)

    data.extra_data = data.extra_data or {}
    data.extra_data.shoudiUser = player
  end,
})

shoudi:addEffect(fk.CardUseFinished, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return data.card.trueName == "slash" and
      (data.extra_data or {}).shoudiUser == player and not player.dead and
      not table.find(data.tos, function(p)
        return not (data.damageDealt and data.damageDealt[p]) and p:isAlive()
      end) and
      table.find(player.room.alive_players, function(p)
        return p.hp <= player.hp
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local num = math.min(#table.filter(room.alive_players, function(p)
      return p.hp <= player.hp
    end), 4)
    player:drawCards(num, shoudi.name)
  end,
})

return shoudi
