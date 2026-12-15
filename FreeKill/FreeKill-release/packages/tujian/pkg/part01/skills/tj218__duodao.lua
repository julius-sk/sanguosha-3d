-- General: tj218__moupanzhangmazhong (谋潘璋&马忠)  Skill: tj218__duodao (夺刀)
-- adapted from tenyear/pkg/tenyear_ex/skills/duodao.lua (GPL-3.0)
local duodao = fk.CreateSkill {
  name = "tj218__duodao",
}

Fk:loadTranslationTable{
  ["tj218__duodao"] = "夺刀",
  [":tj218__duodao"] = "当你成为其他角色使用【杀】的目标后，你可以弃置一张牌，然后获得该角色装备区里的武器牌。若此【杀】未造成伤害，你可以装备该武器牌并视为使用一张【杀】。",

  ["#tj218__duodao-equip"] = "夺刀：此【杀】未造成伤害，你可以装备获得的武器牌并视为使用一张【杀】",
  ["#tj218__duodao-invoke"] = "夺刀：你可以弃置一张牌，获得 %dest 的武器",

}

duodao:addEffect(fk.TargetConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(duodao.name) and
      data.card.trueName == "slash" and data.from ~= player and not player:isNude() and
      #data.from:getEquipments(Card.SubtypeWeapon) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = duodao.name,
      cancelable = true,
      prompt = "#tj218__duodao-invoke::"..data.from.id,
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, {tos = {data.from}, cards = card})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, duodao.name, player, player)
    local from = data.from
    if not from or from.dead or player.dead then return end
    local weapons = from:getEquipments(Card.SubtypeWeapon)
    if #weapons > 0 then
      room:obtainCard(player, weapons, true, fk.ReasonPrey, player, duodao.name)
      -- remember the weapons for the "slash dealt no damage" follow-up
      data.extra_data = data.extra_data or {}
      data.extra_data.tj218__duodao = data.extra_data.tj218__duodao or {}
      data.extra_data.tj218__duodao[tostring(player.id)] = weapons
    end
  end
})

-- If that slash dealt no damage: may equip the weapon and use a virtual slash.
duodao:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player.dead or not (data.extra_data and data.extra_data.tj218__duodao) then return end
    local weapons = data.extra_data.tj218__duodao[tostring(player.id)]
    if not weapons then return end
    if data.damageDealt and next(data.damageDealt) ~= nil then return end
    return table.find(weapons, function(id) return table.contains(player:getCardIds("h"), id) end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = duodao.name,
      prompt = "#tj218__duodao-equip",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local weapons = table.filter(data.extra_data.tj218__duodao[tostring(player.id)], function(id)
      return table.contains(player:getCardIds("h"), id)
    end)
    if #weapons == 0 then return end
    room:moveCardIntoEquip(player, weapons[1], duodao.name, true, player)
    if player.dead then return end
    room:askToUseVirtualCard(player, {
      name = "slash",
      skill_name = duodao.name,
      cancelable = false,
      extra_data = { bypass_times = true, extraUse = true },
    })
  end,
})

-- AI: discard the cheapest card to take an enemy attacker's weapon; afterwards equip it and slash an enemy.
duodao:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local from = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
    if not from or not ai:isEnemy(from) then return {}, 0 end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    local id = cards[1]
    local weapons = from:getEquipments(Card.SubtypeWeapon)
    local v = ai:getBenefitOfEvents(function(logic)
      logic:throwCard({ id }, self.skill_name, ai.player, ai.player)
      logic:obtainCard(ai.player, weapons, true, fk.ReasonPrey, ai.player, self.skill_name)
    end)
    if v < 0 then return {}, 0 end
    return { id }, v
  end,
})
duodao:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    return table.find(ai.room:getOtherPlayers(ai.player, false), function(p) return ai:isEnemy(p) end) ~= nil
  end,
})
-- the discard prompt and the virtual slash both reach this strategy first (askToUseActiveSkill inside the skill)
duodao:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local card = Fk:cloneCard("slash")
    card.skillName = self.skill_name
    local best, best_val = nil, -10000
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = ai.player, tos = { p }, card = card }
      end)
      if v > best_val then best, best_val = p, v end
    end
    if not best then return nil end
    return { {}, { best } }, best_val
  end,
})

return duodao
