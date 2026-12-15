-- General: 界贾诩 (tj279__jiejiaxu)
-- Skill: 游刃 (tj279__youren)
-- original
local youren = fk.CreateSkill {
  name = "tj279__youren",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj279__youren"] = "游刃",
  [":tj279__youren"] = "锁定技，若你使用基本牌和摸两张牌的次数相同时，你使用【杀】无次数限制，锦囊牌视为【洞烛先机】。",

  ["@tj279__youren"] = "游刃",
}

-- 【洞烛先机】 (foresight) comes from the gamemode package's variation cards; without it the filter part is skipped.
local FORESIGHT = "foresight"

local function isBalanced(player)
  return player:getMark("tj279__youren_basic") == player:getMark("tj279__youren_draw")
end

local function updateYouren(player)
  local room = player.room
  room:setPlayerMark(player, "@tj279__youren",
    player:getMark("tj279__youren_basic") .. "/" .. player:getMark("tj279__youren_draw"))
  player:filterHandcards()
end

youren:addAcquireEffect(function (self, player, is_start)
  updateYouren(player)
end)

youren:addLoseEffect(function (self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "@tj279__youren", 0)
  room:setPlayerMark(player, "tj279__youren_basic", 0)
  room:setPlayerMark(player, "tj279__youren_draw", 0)
  player:filterHandcards()
end)

-- count basic cards used
youren:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(youren.name, true) and data.card.type == Card.TypeBasic
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "tj279__youren_basic", 1)
    updateYouren(player)
  end,
})

-- count the times you drew exactly two cards
youren:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if not player:hasSkill(youren.name, true) then return false end
    local n = 0
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand and move.moveReason == fk.ReasonDraw then
        n = n + #move.moveInfo
      end
    end
    return n == 2
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "tj279__youren_draw", 1)
    updateYouren(player)
  end,
})

youren:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card.trueName == "slash" and player:hasSkill(youren.name) and isBalanced(player)
  end,
})

youren:addEffect("filter", {
  mute = true,
  card_filter = function(self, card, player, isJudgeEvent)
    return Fk.all_card_types[FORESIGHT] ~= nil and player:hasSkill(youren.name) and isBalanced(player) and
      card.type == Card.TypeTrick and card.name ~= FORESIGHT and
      table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard(FORESIGHT, card.suit, card.number)
  end,
})

return youren
