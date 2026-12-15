
local yiyu = fk.CreateSkill{
  name = "mini__yiyu",
}

Fk:loadTranslationTable{
  ["mini__yiyu"] = "易羽",
  [":mini__yiyu"] = "出牌阶段限一次或当你进入濒死状态时，你可以将体力值、“羽”数调整至X（X为本局游戏达到过的“羽”最大数量，且至少为1）；"..
  "然后直到当前存活角色中一名对你造成伤害最多的其他角色死亡，〖易羽〗失效且你不能再获得“羽”。",

  ["#mini__yiyu"] = "易羽：是否将体力值和“羽”数调整至%arg？",

  ["$mini__yiyu1"] = "更换羽毛，是为了更好的生存。",
  ["$mini__yiyu2"] = "只有这样，才能得到完美的淬炼。",
}

yiyu:addEffect("active", {
  anim_type = "defensive",
  prompt = function (self, player)
    return "#mini__yiyu:::"..math.max(player:getMark("mini__yiyu_max"), 1)
  end,
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local n = math.max(player:getMark("mini__yiyu_max"), 1)
    player.hp = math.min(player.maxHp, n)
    room:broadcastProperty(player, "hp")
    room:setPlayerMark(player, "@mini__yuanwei", n)
    local dat = {}
    for _, p in ipairs(room:getOtherPlayers(player, false)) do
      dat[p] = 0
    end
    room.logic:getActualDamageEvents(1, function (e)
      local damage = e.data
      if damage.to == player and damage.from and damage.from ~= player and not damage.from.dead then
        dat[damage.from] = dat[damage.from] + damage.damage
      end
    end, Player.HistoryGame)
    local max = 0
    for _, v in pairs(dat) do
      max = math.max(max, v)
    end
    local targets = {}
    for p, v in pairs(dat) do
      if v == max then
        table.insert(targets, p)
      end
    end
    room:setPlayerMark(player, yiyu.name, targets)
  end,
})

yiyu:addEffect(fk.EnterDying, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yiyu.name)
      and player.dying
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = yiyu.name,
      prompt = "#mini__yiyu:::"..math.max(player:getMark("mini__yiyu_max"), 1),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(yiyu.name)
    room:notifySkillInvoked(player, yiyu.name, "support")
    Fk.skills[yiyu.name]:onUse(room, {
      from = player,
    })
  end,
})

yiyu:addEffect(fk.Death, {
  can_refresh = function (self, event, target, player, data)
    return table.contains(player:getTableMark(yiyu.name), target)
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, yiyu.name, 0)
  end,
})

yiyu:addEffect("invalidity", {
  invalidity_func = function (self, from, skill)
    if from:getMark(yiyu.name) ~= 0 then
      return skill:getSkeleton() == yiyu
    end
  end,
})

yiyu:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, yiyu.name, 0)
end)

return yiyu
