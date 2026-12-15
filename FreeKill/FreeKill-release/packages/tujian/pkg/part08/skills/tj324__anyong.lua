-- General: 荀谌 (tj324__xunchen) / Skill: 暗涌 (tj324__anyong)
-- 图鉴原创（官方「暗涌」是弃牌后立即造成伤害，文字不同）
local anyong = fk.CreateSkill {
  name = "tj324__anyong",
}

Fk:loadTranslationTable{
  ["tj324__anyong"] = "暗涌",
  [":tj324__anyong"] = "当一名角色于其回合内首次对另一名角色造成伤害结算完成后，你可以使用或弃置一张非伤害牌，若如此做，此回合结束时，受到该伤害的角色受到你造成的1点伤害。",

  ["#tj324__anyong-use"] = "暗涌：你可以使用一张非伤害牌（取消后可改为弃置），回合结束时对 %dest 造成1点伤害",
  ["#tj324__anyong-discard"] = "暗涌：你可以弃置一张非伤害牌，回合结束时对 %dest 造成1点伤害",
  ["@@tj324__anyong-turn"] = "暗涌",
}

local function pool(player)
  return table.filter(player:getCardIds("he"), function(id)
    return not Fk:getCardById(id).is_damage_card
  end)
end

anyong:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(anyong.name) or not target or player.room.current ~= target or data.to == target or
      data.to.dead or #pool(player) == 0 then return end
    local events = player.room.logic:getActualDamageEvents(1, function(e)
      return e.data.from == target and e.data.to ~= target
    end, Player.HistoryTurn)
    return #events == 1 and events[1].data == data
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = pool(player)
    local use = room:askToUseRealCard(player, {
      pattern = ids,
      skill_name = anyong.name,
      prompt = "#tj324__anyong-use::" .. data.to.id,
      extra_data = { bypass_times = true, extraUse = true },
      cancelable = true,
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
    local cards = room:askToDiscard(player, {
      min_num = 1, max_num = 1, include_equip = true,
      pattern = tostring(Exppattern{ id = ids }),
      skill_name = anyong.name, prompt = "#tj324__anyong-discard::" .. data.to.id,
      cancelable = true, skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cost = event:getCostData(self)
    room:addTableMark(player, "tj324__anyong-turn", data.to.id)
    if not data.to.dead then room:setPlayerMark(data.to, "@@tj324__anyong-turn", 1) end
    if cost.cards then
      room:throwCard(cost.cards, anyong.name, player, player)
    else
      room:useCard(cost.extra_data)
    end
  end,
})

anyong:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and #player:getTableMark("tj324__anyong-turn") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = player:getTableMark("tj324__anyong-turn")
    room:setPlayerMark(player, "tj324__anyong-turn", 0)
    for _, id in ipairs(ids) do
      local to = room:getPlayerById(id)
      if to and not to.dead then
        room:damage{ from = player, to = to, damage = 1, skillName = anyong.name }
      end
    end
  end,
})

-- 只在受伤者是敌人时发动：先看有没有值得用的非伤害牌（交给引擎的“使用实体牌”策略），否则弃一张最不值钱的（不弃桃）
local function anyongVictim(ai)
  return ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3]))
end
anyong:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "AskForUseActiveSkill" then return nil end
    local prompt = ai.data[2] or ""
    if prompt:startsWith("#tj324__anyong") then
      local to = anyongVictim(ai)
      if not (to and ai:isEnemy(to)) then return nil end
    end
    local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
    if aux and aux ~= self then return aux:think(ai) end
    return nil
  end,
})
anyong:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local to = anyongVictim(ai)
    if not (to and ai:isEnemy(to)) then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return anyong
