-- General: 马腾 (tj287__mateng)
-- Skill: 御马 (tj287__yuma)
-- original
local yuma = fk.CreateSkill {
  name = "tj287__yuma",
}

Fk:loadTranslationTable{
  ["tj287__yuma"] = "御马",
  [":tj287__yuma"] = "一名角色使用坐骑牌后，你可以视为对装备区没有坐骑的另一名角色使用一张杀。当一名角色失去坐骑牌时，你可以摸两张牌。",

  ["#tj287__yuma-slash"] = "御马：你可以视为对一名装备区没有坐骑的其他角色使用一张【杀】",
  ["#tj287__yuma-draw"] = "御马：%dest 失去了坐骑牌，是否摸两张牌？",
}

local function isRide(card)
  return card.sub_type == Card.SubtypeOffensiveRide or card.sub_type == Card.SubtypeDefensiveRide
end

local function noRideTargets(player)
  return table.filter(player.room:getOtherPlayers(player, false), function (p)
    return #p:getEquipments(Card.SubtypeOffensiveRide) == 0 and #p:getEquipments(Card.SubtypeDefensiveRide) == 0
  end)
end

yuma:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if not (player:hasSkill(yuma.name) and isRide(data.card)) then return false end
    local slash = Fk:cloneCard("slash")
    slash.skillName = yuma.name
    return table.find(noRideTargets(player), function (p)
      return player:canUseTo(slash, p, { bypass_times = true })
    end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseVirtualCard(player, {
      name = "slash",
      skill_name = yuma.name,
      prompt = "#tj287__yuma-slash",
      cancelable = true,
      extra_data = {
        bypass_times = true,
        extraUse = true,
        exclusive_targets = table.map(noRideTargets(player), Util.IdMapper),
      },
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

--- the first character who lost a mount from any of his areas in this move (user ruling 2026-12-11)
local function rideLoser(data)
  for _, move in ipairs(data) do
    if move.from then
      for _, info in ipairs(move.moveInfo) do
        if (info.fromArea == Card.PlayerEquip or info.fromArea == Card.PlayerHand or
          info.fromArea == Card.PlayerJudge) and isRide(Fk:getCardById(info.cardId)) then
          return move.from
        end
      end
    end
  end
end

yuma:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yuma.name) and rideLoser(data) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local to = rideLoser(data)
    return to ~= nil and player.room:askToSkillInvoke(player, {
      skill_name = yuma.name,
      prompt = "#tj287__yuma-draw::" .. to.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, yuma.name)
  end,
})

-- AI：摸两张总是要；视为【杀】（askToUseVirtualCard 先找到这里）挑收益最高的目标，没有正收益就不出。
yuma:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
yuma:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local card = Fk:cloneCard("slash")
    card.skillName = self.skill_name
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = ai.player, tos = { p }, card = card }
      end)
      if v > best_val then best, best_val = p, v end
    end
    if best then return { {}, { best } }, best_val end
  end,
})

return yuma
