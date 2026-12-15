-- General: tj008__mouzhenji (谋甄姬)  Skill: tj008__luoshen (洛神)
-- original
local skill = fk.CreateSkill {
  name = "tj008__luoshen",
  derived_piles = "tj008__luoshen",
}

Fk:loadTranslationTable{
  ["tj008__luoshen"] = "洛神",
  [":tj008__luoshen"] = "当你失去最后一张红色手牌后，你可以展示牌堆的一张牌，然后若此牌为 1. 黑色：重复此流程，且可以立刻使用此牌或将此牌置于你的武将牌上并于此流程结束时将此牌交给一名其他角色； 2.红色：获得此牌。",

  ["#tj008__luoshen-use"] = "洛神：你可以立刻使用%arg，否则将之置于武将牌上（流程结束时交给一名其他角色）",
  ["#tj008__luoshen-give"] = "洛神：请将武将牌上的“洛神”牌交给其他角色",
}

local function isRed(id)
  return Fk:getCardById(id).color == Card.Red
end

skill:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(skill.name) then return end
    if table.find(player:getCardIds("h"), isRed) then return end
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand and isRed(info.cardId) then
            return true
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    while not player.dead do
      local id = room:getNCards(1)[1]
      if not id then break end
      room:turnOverCardsFromDrawPile(player, { id }, skill.name)
      room:delay(400)
      local card = Fk:getCardById(id)
      if card.color ~= Card.Black then
        -- red (or colourless): gain it and stop
        if room:getCardArea(id) == Card.Processing then
          room:obtainCard(player, id, true, fk.ReasonJustMove, player, skill.name)
        end
        break
      end
      local use = room:askToUseRealCard(player, {
        pattern = { id },
        expand_pile = { id },
        skill_name = skill.name,
        prompt = "#tj008__luoshen-use:::" .. card:toLogString(),
        cancelable = true,
        extra_data = { bypass_times = true, extraUse = true },
      })
      if not use and not player.dead and room:getCardArea(id) == Card.Processing then
        player:addToPile("tj008__luoshen", id, true, skill.name)
      end
      room:cleanProcessingArea({ id })
    end
    if player.dead then return end
    local cards = player:getPile("tj008__luoshen")
    if #cards == 0 then return end
    local others = room:getOtherPlayers(player, false)
    if #others == 0 then
      room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, skill.name, nil, true, player)
      return
    end
    room:askToYiji(player, {
      cards = cards,
      targets = others,
      skill_name = skill.name,
      min_num = #cards,
      max_num = #cards,
      prompt = "#tj008__luoshen-give",
      expand_pile = "tj008__luoshen",
      cancelable = false,
    })
  end,
})

-- AI: always reveal (free cards); the engine's userealcard strategy decides whether to use a black card.
-- Stored cards all go to the friend with the fewest hand cards (an enemy only when no friend is left).
skill:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
local function luoshenTarget(ai)
  local best
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isFriend(p) and (best == nil or p:getHandcardNum() < best:getHandcardNum()) then best = p end
  end
  return best or ai:getEnabledTargets()[1]
end
skill:addAI(Fk.Ltk.AI.newYijiStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil, 0 end
    return cards, 1
  end,
  choose_players = function(self, ai)
    local to = luoshenTarget(ai)
    if not to then return nil, 0 end
    return { to }, 1
  end,
})

return skill
