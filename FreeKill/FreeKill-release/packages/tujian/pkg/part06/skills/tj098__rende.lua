-- General: derived skill (granted by another skill of this part)  Skill: tj098__rende ()
-- adapted from sxrm/pride/skills/rende.lua
local rende = fk.CreateSkill {
  name = "tj098__rende",
}

Fk:loadTranslationTable{
  ["tj098__rende"] = "仁德",
  [":tj098__rende"] = "出牌阶段，你可以将至少一张手牌交给魔关羽。你于本阶段内以此法给出的手牌首次达到两张或更多后，你回复1点体力。",

  ["#tj098__rende-active"] = "发动 仁德，将至少一张手牌交给魔关羽",
}

rende:addEffect("active", {
  anim_type = "support",
  prompt = "#tj098__rende-active",
  min_card_num = 1,
  target_num = 1,
  card_filter = function(self, player, to_select, selected)
    return table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and player:getMark("tj098__weiwo_owner_" .. self.name) == to_select.id
  end,
  on_use = function(self, room, effect)
    local target = effect.tos[1]
    local player = effect.from
    local cards = effect.cards
    local marks = player:getMark("tj098__rende_cards-phase")
    room:moveCardTo(cards, Player.Hand, target, fk.ReasonGive, rende.name, nil, false, player)
    room:addPlayerMark(player, "tj098__rende_cards-phase", #cards)
    if marks < 2 and marks + #cards >= 2 and not player.dead and player:isWounded() then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = rende.name,
      }
    end
  end,
})

-- AI (batch3): give a friendly 魔关羽 the two cheapest hand cards once per phase (when wounded or holding > hp cards).
rende:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    if player:getMark("tj098__rende_cards-phase") >= 2 then return nil end
    local to = table.find(ai.room.alive_players, function(p)
      return player:getMark("tj098__weiwo_owner_" .. self.skill_name) == p.id and ai:isFriend(p)
    end)
    local cards = player:getCardIds("h")
    if not to or #cards < 2 or not (player:isWounded() or #cards > player.hp) then return nil end
    cards = table.simpleClone(cards)
    ai:sortCards(cards, "keep_value")
    return { { cards[1], cards[2] }, { to } }, 50
  end,
})

return rende
