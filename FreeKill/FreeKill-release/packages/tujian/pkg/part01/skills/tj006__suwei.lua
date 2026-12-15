-- General: tj006__jiexuchu (界许褚)  Skill: tj006__suwei (宿卫)
-- original
local skill = fk.CreateSkill {
  name = "tj006__suwei",
}

Fk:loadTranslationTable{
  ["tj006__suwei"] = "宿卫",
  [":tj006__suwei"] = "每轮开始时，你秘密选择一名其他角色。你与其每回合首次受到卡牌造成的伤害时，你可废弃1个装备栏防止此伤害，然后你可以视为对伤害来源使用一张【杀】或【决斗】。",

  ["#tj006__suwei-choose"] = "宿卫：请秘密选择一名其他角色，本轮你可以为其或自己防止伤害",
  ["#tj006__suwei-invoke"] = "宿卫：你可以废除一个装备栏，防止 %dest 受到的伤害",
  ["#tj006__suwei-slot"] = "宿卫：选择要废除的装备栏",
  ["#tj006__suwei-use"] = "宿卫：你可以视为对 %dest 使用一张【杀】或【决斗】",
}

-- Secretly choose another player at the start of each round.
skill:addEffect(fk.RoundStart, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(skill.name) and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      skill_name = skill.name,
      prompt = "#tj006__suwei-choose",
      cancelable = false,
      no_indicate = true,
    })
    if #tos > 0 then
      -- hidden mark (no "@" prefix), so the choice stays secret
      room:setPlayerMark(player, "tj006__suwei_target", tos[1].id)
    end
  end,
})

-- Flag the first card damage each player is about to take in a turn.
skill:addEffect(fk.DamageInflicted, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.card ~= nil and player:getMark("tj006__suwei_damaged-turn") == 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "tj006__suwei_damaged-turn", 1)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj006__suwei_first = true
  end,
})

skill:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(skill.name) and data.card and
      (target == player or player:getMark("tj006__suwei_target") == target.id) and
      data.extra_data and data.extra_data.tj006__suwei_first and
      #player:getAvailableEquipSlots() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = skill.name,
      prompt = "#tj006__suwei-invoke::" .. target.id,
    }) then
      local slots = player:getAvailableEquipSlots()
      local choice = room:askToChoice(player, {
        choices = slots,
        skill_name = skill.name,
        prompt = "#tj006__suwei-slot",
      })
      event:setCostData(self, { tos = { target }, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:abortPlayerArea(player, { event:getCostData(self).choice })
    data:preventDamage()
    local from = data.from
    if player.dead or not from or from.dead or from == player then return end
    room:askToUseVirtualCard(player, {
      name = { "slash", "duel" },
      skill_name = skill.name,
      prompt = "#tj006__suwei-use::" .. from.id,
      cancelable = true,
      extra_data = {
        exclusive_targets = { from.id },
        bypass_distances = true,
        bypass_times = true,
        extraUse = true,
      },
    })
  end,
})

-- AI
-- round start: guard the friend with the lowest hp (anyone if no friend is left)
skill:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (best == nil or p.hp < best.hp) then best = p end
    end
    return { best or ai:getEnabledTargets()[1] }, 1
  end,
})
-- give up a slot only for a hit that matters: 2+ damage, or the victim would drop to 1 hp or below
skill:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
    if not to then return false end
    local data = ai.room.logic:getCurrentEvent().data
    local n = (type(data) == "table" and type(data.damage) == "number") and data.damage or 1
    return n >= 2 or to.hp - n <= 1
  end,
})
-- slot: an empty one first, least useful kinds first
local slot_order = { "TreasureSlot", "OffensiveRideSlot", "DefensiveRideSlot", "WeaponSlot", "ArmorSlot" }
local slot_subtype = {
  TreasureSlot = Card.SubtypeTreasure, OffensiveRideSlot = Card.SubtypeOffensiveRide,
  DefensiveRideSlot = Card.SubtypeDefensiveRide, WeaponSlot = Card.SubtypeWeapon, ArmorSlot = Card.SubtypeArmor,
}
skill:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    for _, s in ipairs(slot_order) do
      if table.contains(choices, s) and #ai.player:getEquipments(slot_subtype[s]) == 0 then return { s }, 1 end
    end
    for _, s in ipairs(slot_order) do
      if table.contains(choices, s) then return { s }, 1 end
    end
    return { choices[1] }, 1
  end,
})
-- the free slash / duel at the damage source: whichever is worth more
skill:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local best, best_v = nil, 0
    for _, name in ipairs({ "slash", "duel" }) do
      local card = Fk:cloneCard(name)
      card.skillName = self.skill_name
      for _, p in ipairs(card:getAvailableTargets(ai.player, ai.data[4] or {})) do
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = { p }, card = card }
        end)
        if v > best_v then best, best_v = { {}, { p }, name }, v end
      end
    end
    return best, best_v
  end,
})

return skill
