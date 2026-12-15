
local dianhu = fk.CreateSkill{
  name = "ofl__dianhu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__dianhu"] = "点虎",
  [":ofl__dianhu"] = "锁定技，游戏开始时，你选择一名其他角色，该角色受到1点伤害或回复1点体力后，你摸一张牌。",

  ["@@ofl__dianhu"] = "点虎",
  ["#ofl__dianhu-choose"] = "点虎：选择一名角色，其受到1点伤害或回复1点体力后，你摸一张牌",

  ["$ofl__dianhu1"] = "预则立，不预则废！",
  ["$ofl__dianhu2"] = "就用你，给我军祭旗！",
}

dianhu:addLoseEffect(function (self, player, is_death)
  if is_death and player:getMark(dianhu.name) ~= 0 then
    local room = player.room
    for _, p in ipairs(room.alive_players) do
      if table.contains(player:getTableMark(dianhu.name), p.id) and
        not table.find(room:getOtherPlayers(player, false), function (q)
          return table.contains(q:getTableMark(dianhu.name), p.id)
        end) then
        room:setPlayerMark(p, "@@ofl__dianhu", 0)
      end
    end
  end
end)

dianhu:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(dianhu.name) and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = dianhu.name,
      prompt = "#dianhu-choose",
      cancelable = false,
    })[1]
    room:setPlayerMark(to, "@@ofl__dianhu", 1)
    room:addTableMark(player, dianhu.name, to.id)
  end,
})

dianhu:addEffect(fk.Damaged, {
  anim_type = "drawcard",
  trigger_times = function (self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(dianhu.name) and table.contains(player:getTableMark(dianhu.name), data.to.id)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, dianhu.name)
  end,
})

dianhu:addEffect(fk.HpRecover, {
  anim_type = "drawcard",
  trigger_times = function (self, event, target, player, data)
    return data.num
  end,
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(dianhu.name) and table.contains(player:getTableMark(dianhu.name), target.id)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, dianhu.name)
  end,
})

return dianhu
