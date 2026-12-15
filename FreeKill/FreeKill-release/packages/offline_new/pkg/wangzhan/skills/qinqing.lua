
local qinqing = fk.CreateSkill {
  name = "wzzz__qinqing",
}

Fk:loadTranslationTable{
  ["wzzz__qinqing"] = "寝情",
  [":wzzz__qinqing"] = "结束阶段，你可以弃置至多X名攻击范围内包含一号位的角色的各一张牌（X为场上存活角色最多阵营的角色数），"..
  "然后若其手牌数：小于一号位，其摸一张牌；大于一号位，你摸一张牌。",

  ["#wzzz__qinqing-choose"] = "寝情：弃置至多%arg名角色各一张牌，根据其手牌数执行效果",

  ["$wzzz__qinqing1"] = "陛下今日不理朝政，退下吧！",
  ["$wzzz__qinqing2"] = "此事咱家自会传达陛下。",
}

local getCount = function (room)
  local n = 0
  for _, p in ipairs(room.alive_players) do
    n = math.max(n, #p:getFriends())
  end
  return n
end

qinqing:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qinqing.name) and player.phase == Player.Finish and
      table.find(player.room.alive_players, function(p)
        return p:inMyAttackRange(player.room:getPlayerBySeat(1)) and not p:isNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return p:inMyAttackRange(room:getPlayerBySeat(1)) and not p:isNude()
    end)
    if not table.find(player:getCardIds("he"), function (id)
      return not player:prohibitDiscard(id)
    end) then
      table.removeOne(targets, player)
    end
    if #targets == 0 then
      room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = qinqing.name,
        pattern = "false",
        prompt = "#wzzz__qinqing-choose:::"..getCount(room),
        cancelable = true,
      })
    else
      local tos = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = getCount(room),
        prompt = "#wzzz__qinqing-choose:::"..getCount(room),
        skill_name = qinqing.name,
        cancelable = true,
      })
      if #tos > 0 then
        room:sortByAction(tos)
        event:setCostData(self, { tos = tos })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    local targets = {}
    for _, p in ipairs(tos) do
      if not p:isNude() then
        if p == player then
          if #room:askToDiscard(player, {
            min_num = 1,
            max_num = 1,
            include_equip = false,
            skill_name = qinqing.name,
            cancelable = false,
          }) > 0 then
            table.insert(targets, p)
          end
        else
          table.insert(targets, p)
          local id = room:askToChooseCard(player, {
            target = p,
            flag = "he",
            skill_name = qinqing.name,
          })
          room:throwCard(id, qinqing.name, p, player)
        end
        if player.dead then break end
      end
    end
    for _, p in ipairs(targets) do
      if p:getHandcardNum() < room:getPlayerBySeat(1):getHandcardNum() then
        if not p.dead then
          p:drawCards(1, qinqing.name)
        end
      elseif p:getHandcardNum() > room:getPlayerBySeat(1):getHandcardNum() then
        if not player.dead then
          player:drawCards(1, qinqing.name)
        end
      end
    end
  end,
})

return qinqing
