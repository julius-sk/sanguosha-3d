
local ganglie = fk.CreateSkill({
  name = "os_mou__ganglie",
  max_branches_use_time = function(self, player)
    local ret = {}
    for _, to in ipairs(Fk:currentRoom().players) do
      ret[tostring(to.id)] = {
        [Player.HistoryGame] = 1,
      }
    end
    return ret
  end,
})

Fk:loadTranslationTable{
  ["os_mou__ganglie"] = "刚烈",
  [":os_mou__ganglie"] = "出牌阶段限一次，你可以选择任意名本局游戏对你造成过伤害的角色，对这些角色各造成2点伤害（每局游戏每名角色限一次）。",

  ["#os_mou__ganglie"] = "刚烈：对任意名对你造成过伤害的角色各造成2点伤害",

  ["$os_mou__ganglie1"] = "男儿当战阵搏命，岂能因伤退却？",
  ["$os_mou__ganglie2"] = "便要让尔血债血偿！",
}

ganglie:addEffect("active", {
  anim_type = "offensive",
  prompt = "#os_mou__ganglie",
  card_num = 0,
  min_target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(ganglie.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return table.contains(player:getTableMark("os_mou__ganglie_enemy"), to_select.id) and
      ganglie:withinBranchTimesLimit(player, tostring(to_select.id), Player.HistoryGame)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:sortByAction(effect.tos)
    for _, to in ipairs(effect.tos) do
      if to:isAlive() then
        player:addSkillBranchUseHistory(ganglie.name, tostring(to.id), 1)
        room:damage{
          from = player,
          to = to,
          damage = 2,
          skillName = ganglie.name,
        }
      end
    end
  end,
})

ganglie:addEffect(fk.Damaged, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(ganglie.name, true) and
      data.from
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "os_mou__ganglie_enemy", data.from.id)
  end,
})

ganglie:addAcquireEffect(function (self, player, is_start)
  if not is_start then
    local room = player.room
    local enemies = {}
    room.logic:getActualDamageEvents(1, function(e)
      local damage = e.data
      if damage.from and damage.to == player then
        table.insertIfNeed(enemies, damage.from.id)
      end
    end, Player.HistoryGame)
    room:setPlayerMark(player, "os_mou__ganglie_enemy", enemies)
  end
end)

return ganglie
