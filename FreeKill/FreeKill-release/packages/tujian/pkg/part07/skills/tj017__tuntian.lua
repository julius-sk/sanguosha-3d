-- General: 界邓艾 (tj017__jiedengai) / Skill: 屯田 (tj017__tuntian)
-- adapted from shzl/pkg/mountain/skills/tuntian.lua + jixi.lua (FreeKill community package, GPL-3.0)；
-- ♥ 获得判定牌、“田”当【逐近弃远】/【出其不意】使用是图鉴版的改动
local tuntian = fk.CreateSkill {
  name = "tj017__tuntian",
  derived_piles = "tj017__tuntian_field",
}

Fk:loadTranslationTable{
  ["tj017__tuntian"] = "屯田",
  [":tj017__tuntian"] = "当你于回合外失去牌后，你可以进行判定：若为♥，则你获得此判定牌；否则你将生效后的判定牌置于你的武将牌上，称为“田”；你计算与其他角色的距离-X（X为“田”的数量）。 你可以将一张“田”当【逐近弃远】使用，你可以将两张相同花色的“田”当该花色的【出其不意】使用。",

  ["tj017__tuntian_field"] = "田",
  ["#tj017__tuntian"] = "屯田：将一张“田”当【逐近弃远】使用，或将两张同花色的“田”当【出其不意】使用",
}

tuntian:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tuntian.name) and player.room.current ~= player then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:judge{
      who = player,
      reason = tuntian.name,
      pattern = ".|.|^heart",
    }
  end,
})

tuntian:addEffect(fk.FinishJudge, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and data.reason == tuntian.name and
      player.room:getCardArea(data.card) == Card.Processing
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    if data.card.suit == Card.Heart then
      player.room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, tuntian.name)
    else
      player:addToPile("tj017__tuntian_field", data.card, true, tuntian.name)
    end
  end,
})

tuntian:addEffect("distance", {
  correct_func = function(self, from, to, card)
    if from:hasSkill(tuntian.name) then
      return -#table.filter(from:getPile("tj017__tuntian_field"), function(id)
        return not (card and table.contains(Card:getIdList(card), id))
      end)
    end
  end,
})

-- 选一张“田”= 逐近弃远；选两张同花色的“田”= 该花色的出其不意
tuntian:addEffect("viewas", {
  anim_type = "control",
  pattern = "chasing_near,unexpectation",
  prompt = "#tj017__tuntian",
  expand_pile = "tj017__tuntian_field",
  card_filter = function(self, player, to_select, selected)
    if not table.contains(player:getPile("tj017__tuntian_field"), to_select) then return false end
    if #selected == 0 then return true end
    return #selected == 1 and Fk:getCardById(to_select).suit == Fk:getCardById(selected[1]).suit and
      Fk:getCardById(to_select).suit ~= Card.NoSuit
  end,
  view_as = function(self, player, cards)
    local c
    if #cards == 1 then
      c = Fk:cloneCard("chasing_near")
      c:addSubcard(cards[1])
    elseif #cards == 2 then
      c = Fk:cloneCard("unexpectation")
      c:addSubcards(cards)
      -- 两张子牌的虚拟牌默认无花色，牌面要求是「该花色的」
      local first = Fk:getCardById(cards[1])
      c.suit = first.suit
      c.color = first.color
    else
      return
    end
    c.skillName = tuntian.name
    return c
  end,
  enabled_at_play = function(self, player)
    return #player:getPile("tj017__tuntian_field") > 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and #player:getPile("tj017__tuntian_field") > 0
  end,
})

-- AI (batch3): always judge; play phase: use 田 as 逐近弃远 / 出其不意 when the simulation is positive.
tuntian:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
tuntian:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local pile = ai.player:getPile("tj017__tuntian_field")
    local best, best_val = nil, 0
    local function try(ids)
      for _, id in ipairs(ids) do ai:selectCard(id, true) end
      local card = ai:getSelectedCard()
      if card then
        for targets in self:searchTargetSelections(ai) do
          if #targets > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = ai.player, tos = targets, card = card }
            end) - 20 * #ids
            if v > best_val then best, best_val = { table.simpleClone(ids), targets }, v end
          end
        end
      end
      ai:unSelectAllTargets()
      for i = #ids, 1, -1 do ai:selectCard(ids[i], false) end
    end
    for i, a in ipairs(pile) do
      try({ a })
      for j = i + 1, #pile do
        if Fk:getCardById(a).suit == Fk:getCardById(pile[j]).suit then try({ a, pile[j] }) end
      end
    end
    return best, best_val
  end,
})

return tuntian
