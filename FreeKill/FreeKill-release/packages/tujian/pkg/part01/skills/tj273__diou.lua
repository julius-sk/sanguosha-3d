-- General: tj273__lediaochan (乐貂蝉)  Skill: tj273__diou (低讴)
-- adapted from tenyear/pkg/tenyear_huicui/skills/diou.lua (GPL-3.0)
local diou = fk.CreateSkill {
  name = "tj273__diou",
}

Fk:loadTranslationTable{
  ["tj273__diou"] = "低讴",
  [":tj273__diou"] = "当你使用或打出“檀板”牌结算结束后，你可以展示一张不为“檀板”牌的手牌，视为使用之。若此牌与你使用的“檀板”牌牌名相同或此次为你本回合首次以此法展示此牌，你摸两张牌。",

  ["#tj273__diou-invoke"] = "低讴：你可以展示一张非“檀板”牌并视为使用之",
  ["#tj273__diou-use"] = "低讴：视为使用【%arg】",
}

local spec = {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    -- a real (non-converted) card that carried the mark while in hand
    return target == player and player:hasSkill(diou.name) and
      not player:isKongcheng() and not data.card:isVirtual() and data:hasMark("@@tj273__tanban-inhand") and
      table.find(player:getCardIds("h"), function(id)
        return Fk:getCardById(id):getMark("@@tj273__tanban-inhand") == 0
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id):getMark("@@tj273__tanban-inhand") == 0
    end)
    if #ids == 0 then return false end
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#tj273__diou-invoke",
      skill_name = diou.name,
      cancelable = true,
    })
    if cards and #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = event:getCostData(self).cards[1]
    local card = Fk:getCardById(id)
    local draw = not table.contains(player:getTableMark("tj273__diou-turn"), id)
    if draw then
      room:addTableMark(player, "tj273__diou-turn", id)
    else
      draw = card.trueName == data.card.trueName
    end
    player:showCards(id)
    if player.dead then return end
    -- only basic cards and ordinary tricks can be used as a card without subcards
    if card.type == Card.TypeBasic or card:isCommonTrick() then
      room:askToUseVirtualCard(player, {
        name = card.name,
        skill_name = diou.name,
        prompt = "#tj273__diou-use:::"..card.name,
        cancelable = false,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
    end
    if draw and not player.dead then
      player:drawCards(2, diou.name)
    end
  end,
}

diou:addEffect(fk.CardUseFinished, spec)
diou:addEffect(fk.CardRespondFinished, spec)

-- AI：几乎总发动：本回合没展示过的牌必摸两张（+100），再按视为使用的价值加分（受伤时桃、无中生有、能杀到敌人的杀、
-- 决斗、拆顺）；南蛮/万箭这类会误伤队友的不选。随后的视为使用挑收益最高的目标（不可取消，没有正收益也选最好的）。
local useScore = { ex_nihilo = 80, duel = 50, snatch = 40, dismantlement = 40, fire_attack = 20 }
diou:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local player = ai.player
    local shown = player:getTableMark("tj273__diou-turn")
    local best, best_v = nil, 0
    for _, id in ipairs(ai:getEnabledCards()) do
      local c = Fk:getCardById(id)
      local v = table.contains(shown, id) and 0 or 100
      if c.trueName == "peach" then
        v = v + (player:isWounded() and 80 or 0)
      elseif c.trueName == "slash" then
        if table.find(ai.room:getOtherPlayers(player, false), function(p)
          return ai:isEnemy(p) and player:canUseTo(c, p, { bypass_times = true })
        end) then v = v + 60 end
      elseif c.trueName == "savage_assault" or c.trueName == "archery_attack" then
        v = v - 150
      else
        v = v + (useScore[c.trueName] or 0)
      end
      if v > best_v then best, best_v = id, v end
    end
    return best and { best } or {}, best_v
  end,
})

diou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "AskForUseActiveSkill" then return nil end
    if ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local card = ai:getSelectedCard()
    if not card then return nil end
    local best, best_val
    for targets in self:searchTargetSelections(ai) do
      local tos = #targets > 0 and targets or { ai.player }
      local v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = ai.player, tos = tos, card = card }
      end)
      if best_val == nil or v > best_val then best, best_val = { {}, targets }, v end
    end
    return best, best_val or 0
  end,
})

return diou
