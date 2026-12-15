-- General: 曹芳 (tj071__caofang)
-- Skill: 傀帝 (tj071__guidi)
-- original

local guidi = fk.CreateSkill{
  name = "tj071__guidi",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["tj071__guidi"] = "傀帝",
  [":tj071__guidi"] = "主公技，其他魏势力的回合结束时可以让你最多依次使用X张不同牌名的牌。（X为其本回合造成的伤害值）",

  ["#tj071__guidi-invoke"] = "傀帝：你可以令 %dest 依次使用至多%arg张不同牌名的牌",
  ["#tj071__guidi-use"] = "傀帝：你可以使用一张牌（第%arg张，共%arg2张，牌名须与之前不同）",
}

guidi:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target ~= player and player:hasSkill(guidi.name) and target.kingdom == "wei" and not target.dead then
      local n = 0
      player.room.logic:getActualDamageEvents(1, function(e)
        if e.data.from == target then
          n = n + e.data.damage
        end
      end, Player.HistoryTurn)
      if n > 0 then
        event:setCostData(self, { extra_data = n })
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local n = event:getCostData(self).extra_data
    -- the other wei player decides
    if player.room:askToSkillInvoke(target, {
      skill_name = guidi.name,
      prompt = "#tj071__guidi-invoke::"..player.id..":"..n,
    }) then
      event:setCostData(self, { tos = { player }, extra_data = n })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).extra_data
    local names = {}
    for i = 1, n do
      if player.dead then break end
      local ids = table.filter(player:getHandlyIds(), function(id)
        return not table.contains(names, Fk:getCardById(id).trueName)
      end)
      if #ids == 0 then break end
      local use = room:askToUseRealCard(player, {
        pattern = ids,
        skill_name = guidi.name,
        prompt = "#tj071__guidi-use:::"..i..":"..n,
        cancelable = true,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
      if not use then break end
      table.insert(names, use.card.trueName)
    end
  end,
})

-- AI（询问的是那名魏势力角色）：主公是队友才让其出牌
guidi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local parts = (ai.data[2] or ""):split(":")
    local lord = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    return lord ~= nil and ai:isFriend(lord)
  end,
})

return guidi
