-- General: 群甄姬 (tj341__qunzhenji) / Skill: 惠济
-- original
local huiji = fk.CreateSkill {
  name = "tj341__huiji",
}

Fk:loadTranslationTable{
  ["tj341__huiji"] = "惠济",
  [":tj341__huiji"] = "出牌阶段限一次，你可以令一名角色摸两张牌或使用牌堆中的一张装备牌。若其手牌数不小于存活角色数，视为其使用一张【五谷丰登】（亮出牌堆顶的牌改为亮出其手牌，且此牌结算后，其获得其余的牌）。",
  ["#tj341__huiji"] = "惠济：令一名角色摸两张牌或使用牌堆中的一张装备牌",
  ["tj341__huiji_draw"] = "摸两张牌",
  ["tj341__huiji_equip"] = "使用牌堆中的一张装备牌",
}

huiji:addEffect("active", {
  anim_type = "support",
  prompt = "#tj341__huiji",
  max_phase_use_time = 1,
  card_num = 0,
  target_num = 1,
  interaction = function(self, player)
    return UI.ComboBox { choices = { "tj341__huiji_draw", "tj341__huiji_equip" } }
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    if self.interaction.data == "tj341__huiji_equip" then
      local ids = table.filter(room.draw_pile, function(id)
        local card = Fk:getCardById(id)
        return card.type == Card.TypeEquip and target:canUseTo(card, target)
      end)
      if #ids > 0 then
        room:useCard{
          from = target,
          tos = { target },
          card = Fk:getCardById(table.random(ids)),
        }
      end
    else
      target:drawCards(2, huiji.name)
    end
    if target.dead or target:getHandcardNum() < #room.alive_players or target:isKongcheng() then return end
    local card = Fk:cloneCard("amazing_grace")
    card.skillName = huiji.name
    if target:prohibitUse(card) then return end
    local tos = table.filter(room:getAlivePlayers(), function(p)
      return not target:isProhibited(p, card)
    end)
    if #tos == 0 then return end
    room:useCard{
      from = target,
      tos = tos,
      card = card,
      extraUse = true,
      extra_data = {
        orig_cards = table.simpleClone(target:getCardIds("h")),
        tj341__huiji_owner = target.id,
      },
    }
  end,
})

-- the cards left over by this amazing_grace go back to the user instead of the discard pile
huiji:addEffect(fk.BeforeCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player.dead then return false end
    local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not e then return false end
    local use = e.data
    if not (use.extra_data and use.extra_data.tj341__huiji_owner == player.id) then return false end
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonPutIntoDiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.Processing and table.contains(use.extra_data.orig_cards or {}, info.cardId) then
            return true
          end
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local orig = e.data.extra_data.orig_cards or {}
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonPutIntoDiscardPile and
        #move.moveInfo > 0 and table.every(move.moveInfo, function(info)
          return info.fromArea == Card.Processing and table.contains(orig, info.cardId)
        end) then
        move.to = player
        move.toArea = Card.PlayerHand
        move.moveReason = fk.ReasonJustMove
        move.skillName = huiji.name
        move.moveVisible = true
      end
    end
  end,
})

-- AI：令自己或队友摸两张（按推演收益挑人）；只在目标装备区为空时改为装一件牌堆里的装备
huiji:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 8,
  think = function(self, ai)
    local best, best_val = nil, 0
    for _, p in ipairs(ai.room.alive_players) do
      if ai:isFriend(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:drawCards(p, 2, self.skill_name)
        end)
        if v > best_val then best, best_val = p, v end
      end
    end
    if not best then return nil end
    local choice = #best:getCardIds("e") == 0 and "tj341__huiji_equip" or "tj341__huiji_draw"
    return { {}, { best }, choice }, best_val
  end,
})

return huiji
