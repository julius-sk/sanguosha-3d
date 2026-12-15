
local nimou = fk.CreateSkill {
  name = "ofl__nimou",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl__nimou"] = "逆谋",
  [":ofl__nimou"] = "限定技，准备阶段，你可以失去任意点体力上限并选择等量名其他角色，这些角色休整直到有角色死亡或此后其他角色均进行了回合。",

  ["#ofl__nimou-choose"] = "逆谋：失去任意点体力上限，令等量角色休整！",
}

nimou:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(nimou.name) and player.phase == Player.Start and
      player:usedSkillTimes(nimou.name, Player.HistoryGame) == 0 and
      #player.room:getOtherPlayers(player, false) > 0 and player.maxHp > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      skill_name = nimou.name,
      min_num = 1,
      max_num = player.maxHp,
      targets = room:getOtherPlayers(player, false),
      prompt = "#ofl__nimou-choose:::"..player.maxHp,
      cancelable = true,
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
    room:changeMaxHp(player, -#tos)
    local others = {}
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if table.contains(tos, p) then
        room:addPlayerMark(p, MarkEnum.PlayerRemoved, 1)
        room:setPlayerRest(p, 998)
      else
        table.insert(others, p)
      end
    end
    room:setBanner(nimou.name, { others, tos })
  end,
})

nimou:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player and player.room:getBanner(nimou.name)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local banner = room:getBanner(nimou.name)
    local others = banner[1]
    table.removeOne(others, player)
    if #others == 0 then
      for _, p in ipairs(banner[2]) do
        if not p.dead then
          room:removePlayerMark(p, MarkEnum.PlayerRemoved, 1)
          room:setPlayerRest(p, 0)
        end
      end
      room:setBanner(nimou.name, nil)
    else
      banner[1] = others
      room:setBanner(nimou.name, banner)
    end
  end,
})

nimou:addEffect(fk.Death, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player.room:getBanner(nimou.name)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local banner = room:getBanner(nimou.name)
    for _, p in ipairs(banner[2]) do
      if not p.dead then
        room:removePlayerMark(p, MarkEnum.PlayerRemoved, 1)
        room:setPlayerRest(p, 0)
      end
    end
    room:setBanner(nimou.name, nil)
  end,
})

nimou:addEffect(fk.PreTurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and table.contains(((Fk:currentRoom():getBanner(nimou.name) or {})[2] or {}), player)
  end,
  on_refresh = function (self, event, target, player, data)
    data.turn_end = true
  end,
})

nimou:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return table.contains(((Fk:currentRoom():getBanner(nimou.name) or {})[2] or {}), player)
  end,
  is_prohibited = function(self, from, to, card)
    return to and card and table.contains(((Fk:currentRoom():getBanner(nimou.name) or {})[2] or {}), to)
  end,
})

nimou:addEffect(fk.PreHpRecover, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(((Fk:currentRoom():getBanner(nimou.name) or {})[2] or {}), player)
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventRecover()
  end,
})

nimou:addEffect(fk.PreHpLost, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(((Fk:currentRoom():getBanner(nimou.name) or {})[2] or {}), player)
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventHpLost()
  end,
})

nimou:addEffect(fk.DamageInflicted, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(((Fk:currentRoom():getBanner(nimou.name) or {})[2] or {}), player)
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventDamage()
  end,
})

return nimou
