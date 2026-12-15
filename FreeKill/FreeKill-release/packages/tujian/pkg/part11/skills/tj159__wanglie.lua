-- General: 军陈到 (tj159__junchendao) / Skill: 往烈 (tj159__wanglie)  -- original
local wanglie = fk.CreateSkill {
  name = "tj159__wanglie",
}

Fk:loadTranslationTable{
  ["tj159__wanglie"] = "往烈",
  [":tj159__wanglie"] = "每回合每项限一次，当你使用伤害牌时，若你手牌中没有与之同名的牌，你可以选择令此牌伤害+1并摸两张牌; 当你成为伤害牌目标时，若你手牌中有与之同名的牌，你可以弃置所有与之同名的牌并对伤害牌使用者造成一点伤害。",
  ["#tj159__wanglie-buff"] = "往烈：你可以令%arg伤害+1并摸两张牌",
  ["#tj159__wanglie-counter"] = "往烈：你可以弃置手牌中所有【%arg】，对 %dest 造成1点伤害",
}

local function sameName(player, card)
  return table.filter(player:getCardIds("h"), function(id)
    return Fk:getCardById(id).trueName == card.trueName
  end)
end

wanglie:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wanglie.name) and data.card.is_damage_card and
      player:getMark("tj159__wanglie1-turn") == 0 and #sameName(player, data.card) == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = wanglie.name,
      prompt = "#tj159__wanglie-buff:::" .. data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "tj159__wanglie1-turn", 1)
    data.additionalDamage = (data.additionalDamage or 0) + 1
    player:drawCards(2, wanglie.name)
  end,
})

wanglie:addEffect(fk.TargetConfirming, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wanglie.name) and data.card.is_damage_card and
      player:getMark("tj159__wanglie2-turn") == 0 and data.from and not data.from.dead and
      table.find(sameName(player, data.card), function(id) return not player:prohibitDiscard(id) end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = wanglie.name,
      prompt = "#tj159__wanglie-counter::" .. data.from.id .. ":" .. data.card.trueName,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj159__wanglie2-turn", 1)
    room:throwCard(sameName(player, data.card), wanglie.name, player, player)
    if not data.from.dead then
      room:damage{ from = player, to = data.from, damage = 1, skillName = wanglie.name }
    end
  end,
})

-- AI：①（使用伤害牌时 +1 并摸两张）：目标里敌方不少于友方就发动；
-- ②（被伤害牌指定时弃同名手牌反击 1 点）：只反击敌人，且推演「弃这些牌 + 对其造成 1 点伤害」收益为正。
wanglie:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2] or ""
    local player = ai.player
    if prompt:startsWith("#tj159__wanglie-buff") then
      local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      if not e then return true end
      local enemies, friends = 0, 0
      for _, p in ipairs(e.data.tos or {}) do
        if ai:isEnemy(p) then enemies = enemies + 1 elseif ai:isFriend(p) then friends = friends + 1 end
      end
      return enemies >= friends
    end
    local parts = prompt:split(":")
    local id = tonumber(parts[3])
    local from = id and ai.room:getPlayerById(id)
    if not (from and ai:isEnemy(from)) then return false end
    local ids = table.filter(player:getCardIds("h"), function(cid)
      return Fk:getCardById(cid).trueName == parts[4]
    end)
    return ai:getBenefitOfEvents(function(logic)
      logic:throwCard(ids, self.skill_name, player, player)
      logic:damage { from = player, to = from, damage = 1, skillName = self.skill_name }
    end) > 0
  end,
})

return wanglie
