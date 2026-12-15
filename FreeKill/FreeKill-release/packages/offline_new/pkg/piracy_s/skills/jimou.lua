
local jimou = fk.CreateSkill {
  name = "ofl__jimou",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl__jimou"] = "极谋",
  [":ofl__jimou"] = "限定技，准备阶段，你可以失去任意点体力上限并选择一名其他角色，除你与其之外的角色休整直到有角色死亡或此后你与其进行了等量个回合。",

  ["#ofl__jimou-choose"] = "极谋：失去任意点体力上限，选择一名角色，你与其之外的角色休整！",
}

jimou:addAuxActiveSkill("#ofl__jimou_active", {
  interaction = function (self, player)
    return UI.Spin {
      from = 1,
      to = player.maxHp,
    }
  end,
  card_num = 0,
  target_num = 1,
  target_filter = function (self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player
  end,
})

jimou:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jimou.name) and player.phase == Player.Start and
      player:usedSkillTimes(jimou.name, Player.HistoryGame) == 0 and
      #player.room:getOtherPlayers(player, false) > 0 and player.maxHp > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ofl__jimou_active",
      prompt = "#ofl__jimou-choose",
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local n = event:getCostData(self).choice
    room:changeMaxHp(player, -event:getCostData(self).choice)
    if player.dead and to.dead then return end
    local others = {}
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if to ~= p then
        table.insert(others, p)
        room:addPlayerMark(p, MarkEnum.PlayerRemoved, 1)
        room:setPlayerRest(p, 999)
      end
    end
    room:setBanner(jimou.name, { n, others, { player, to } })
  end,
})

jimou:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player and player.room:getBanner(jimou.name)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local banner = room:getBanner(jimou.name)
    local n = banner[1]
    if table.contains(banner[3], target) then
      n = n - 1
    end
    if n == 0 then
      for _, p in ipairs(banner[2]) do
        if not p.dead then
          room:removePlayerMark(p, MarkEnum.PlayerRemoved, 1)
          room:setPlayerRest(p, 0)
        end
      end
      room:setBanner(jimou.name, nil)
    else
      banner[1] = n
      room:setBanner(jimou.name, banner)
    end
  end,
})

jimou:addEffect(fk.SkillEffect, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(((Fk:currentRoom():getBanner(jimou.name) or {})[2] or {}), player)
  end,
  on_refresh = function(self, event, target, player, data)
    data.prevented = true
  end
})


jimou:addEffect(fk.Death, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player.room:getBanner(jimou.name)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local banner = room:getBanner(jimou.name)
    for _, p in ipairs(banner[2]) do
      if not p.dead then
        room:removePlayerMark(p, MarkEnum.PlayerRemoved, 1)
        room:setPlayerRest(p, 0)
      end
    end
    room:setBanner(jimou.name, nil)
  end,
})

jimou:addEffect(fk.PreTurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and table.contains(((Fk:currentRoom():getBanner(jimou.name) or {})[2] or {}), player)
  end,
  on_refresh = function (self, event, target, player, data)
    data.turn_end = true
  end,
})

jimou:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return table.contains(((Fk:currentRoom():getBanner(jimou.name) or {})[2] or {}), player)
  end,
  is_prohibited = function(self, from, to, card)
    return to and card and table.contains(((Fk:currentRoom():getBanner(jimou.name) or {})[2] or {}), to)
  end,
})

jimou:addEffect(fk.PreHpRecover, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(((Fk:currentRoom():getBanner(jimou.name) or {})[2] or {}), player)
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventRecover()
  end,
})

jimou:addEffect(fk.PreHpLost, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(((Fk:currentRoom():getBanner(jimou.name) or {})[2] or {}), player)
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventHpLost()
  end,
})

jimou:addEffect(fk.DamageInflicted, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(((Fk:currentRoom():getBanner(jimou.name) or {})[2] or {}), player)
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventDamage()
  end,
})

return jimou
