-- General: 谋鲁肃 (tj205__moulusu) / Skill: 明势 (tj205__mingshi)
-- adapted from tenyear/pkg/tenyear_mou/skills/mingshi.lua (FreeKill community package, GPL-3.0)
local mingshi = fk.CreateSkill {
  name = "tj205__mingshi",
}

Fk:loadTranslationTable{
  ["tj205__mingshi"] = "明势",
  [":tj205__mingshi"] = "摸牌阶段，你可以多摸两张牌，然后展示三张手牌并令一名其他角色获得其中一张，若你手牌数不为全场最多，你再摸两张牌。",

  ["#tj205__mingshi-give"] = "明势：展示三张手牌，令一名其他角色获得其中一张",
  ["#tj205__mingshi-choose"] = "明势：获得其中一张牌",

}

mingshi:addEffect(fk.DrawNCards, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mingshi.name)
  end,
  on_use = function (self, event, target, player, data)
    data.n = data.n + 2
    player.room:setPlayerMark(player, "tj205__mingshi-phase", 1)
  end,
})

mingshi:addEffect(fk.AfterDrawNCards, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and player:getMark("tj205__mingshi-phase") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj205__mingshi-phase", 0)
    if player:getHandcardNum() > 2 and #room:getOtherPlayers(player, false) > 0 then
      local tos, cards = room:askToChooseCardsAndPlayers(player, {
        min_num = 1,
        max_num = 1,
        min_card_num = 3,
        max_card_num = 3,
        targets = room:getOtherPlayers(player, false),
        pattern = ".|.|.|hand",
        prompt = "#tj205__mingshi-give",
        skill_name = mingshi.name,
        cancelable = false,
      })
      if #cards < 3 then
        cards = table.random(player:getCardIds("h"), 3)
      end
      if #tos == 0 then
        tos = { room:getOtherPlayers(player, false)[1] }
      end
      player:showCards(cards)
      cards = table.filter(cards, function(id)
        return table.contains(player:getCardIds("h"), id)
      end)
      local to = tos[1]
      if not to.dead and #cards > 0 then
        local card = room:askToChooseCard(to, {
          target = player,
          flag = { card_data = {{ player.general, cards }} },
          skill_name = mingshi.name,
          prompt = "#tj205__mingshi-choose",
        })
        room:moveCardTo(card, Card.PlayerHand, to, fk.ReasonPrey, mingshi.name, nil, true, to)
        if player.dead then return end
      end
    end
    if table.find(room.alive_players, function (p)
      return p:getHandcardNum() > player:getHandcardNum()
    end) then
      player:drawCards(2, mingshi.name)
    end
  end,
})

-- AI (batch3): always draw 2 more; show the 3 cheapest hand cards to the friend with fewest hand cards.
mingshi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
local function mingshiPlan(ai)
  if ai.mem.mingshi ~= nil then return ai.mem.mingshi end
  local cards = ai:getEnabledCards()
  ai:sortCards(cards, "keep_value")
  local targets = ai:getEnabledTargets()
  if #targets == 0 then targets = ai.room:getOtherPlayers(ai.player, false) end
  local best
  for _, p in ipairs(targets) do
    if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
  end
  ai.mem.mingshi = { best or targets[1], table.slice(cards, 1, 4) }
  return ai.mem.mingshi
end
mingshi:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai) return mingshiPlan(ai)[2], 1 end,
  choose_players = function(self, ai) return { mingshiPlan(ai)[1] }, 1 end,
})

return mingshi
