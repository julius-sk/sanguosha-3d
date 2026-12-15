-- General: 谋廖化 (tj127__mouliaohua) / Skill: 当先 (tj127__dangxian)
-- original
local dangxian = fk.CreateSkill{
  name = "tj127__dangxian",
}

Fk:loadTranslationTable{
  ["tj127__dangxian"] = "当先",
  [":tj127__dangxian"] = "你可以于以下时机使用一张牌: 1.每轮开始时; 2.有角色死亡的回合结束后; 3.同势力角色的回合开始时。此牌结算完成后，你加一点体力上限并删除对应选项，然后摸你已损失体力+1张牌。",

  ["#tj127__dangxian-use"] = "当先：你可以使用一张牌（%arg），结算后加1点体力上限并删除此时机，然后摸已损失体力值+1张牌",
  ["tj127__dangxian1"] = "每轮开始时",
  ["tj127__dangxian2"] = "有角色死亡的回合结束后",
  ["tj127__dangxian3"] = "同势力角色的回合开始时",
  ["@tj127__dangxian"] = "当先",
}

-- Mark "tj127__dangxian_removed": list of deleted option indexes (1..3). Shared with tj127__fuli.
local function updateMark(player)
  local removed = player:getTableMark("tj127__dangxian_removed")
  local left = {}
  for i = 1, 3 do
    if not table.contains(removed, i) then
      table.insert(left, tostring(i))
    end
  end
  player.room:setPlayerMark(player, "@tj127__dangxian", #left > 0 and table.concat(left, ",") or "×")
end

local function makeSpec(index, extra_check)
  return {
    anim_type = "offensive",
    can_trigger = function(self, event, target, player, data)
      return player:hasSkill(dangxian.name) and
        not table.contains(player:getTableMark("tj127__dangxian_removed"), index) and
        extra_check(event, target, player, data)
    end,
    on_cost = function(self, event, target, player, data)
      local use = player.room:askToPlayCard(player, {
        skill_name = dangxian.name,
        prompt = "#tj127__dangxian-use:::tj127__dangxian"..index,
        cancelable = true,
        skip = true,
        extra_data = { bypass_times = true, extraUse = true },
      })
      if use then
        event:setCostData(self, { extra_data = use })
        return true
      end
    end,
    on_use = function(self, event, target, player, data)
      local room = player.room
      local use = event:getCostData(self).extra_data
      room:useCard(use)
      if player.dead then return end
      room:changeMaxHp(player, 1)
      if player.dead then return end
      room:addTableMarkIfNeed(player, "tj127__dangxian_removed", index)
      updateMark(player)
      player:drawCards(player:getLostHp() + 1, dangxian.name)
    end,
  }
end

dangxian:addEffect(fk.RoundStart, makeSpec(1, function (event, target, player, data)
  return true
end))

dangxian:addEffect(fk.TurnEnd, makeSpec(2, function (event, target, player, data)
  return #player.room.logic:getEventsOfScope(GameEvent.Death, 1, Util.TrueFunc, Player.HistoryTurn) > 0
end))

dangxian:addEffect(fk.TurnStart, makeSpec(3, function (event, target, player, data)
  return target and target.kingdom == player.kingdom
end))

dangxian:addAcquireEffect(function (self, player, is_start)
  updateMark(player)
end)

dangxian:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tj127__dangxian", 0)
end)

return dangxian
