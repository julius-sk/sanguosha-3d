-- General: tj252__lukai (陆凯)  Skill: tj252__bushi (卜筮)
-- original (mechanic follows the official Lu Kai "bushi")
local skill = fk.CreateSkill {
  name = "tj252__bushi",
}

Fk:loadTranslationTable{
  ["tj252__bushi"] = "卜筮",
  [":tj252__bushi"] = "你使用♠牌无次数限制；当你使用或打出♥牌时，你摸两张牌；当你成为♣牌的目标或结束阶段，你获得一张♦牌。准备阶段，你可以重新分配四种花色。",

  ["@tj252__bushi"] = "卜筮",
  ["#tj252__bushi-invoke"] = "卜筮：你可以重新分配四种花色对应的效果",
  ["#tj252__bushi1"] = "卜筮：选择“使用此花色牌无次数限制”的花色",
  ["#tj252__bushi2"] = "卜筮：选择“使用或打出此花色牌时摸两张牌”的花色",
  ["#tj252__bushi3"] = "卜筮：选择“成为此花色牌的目标后获得一张牌”的花色（剩余的花色为获得的牌的花色）",
}

local default_suits = { "log_spade", "log_heart", "log_club", "log_diamond" }

--- Suit (as "log_xxx") currently bound to the idx-th effect.
---@param player Player
---@param idx integer
---@return string
local function getSuit(player, idx)
  local mark = player:getTableMark("@tj252__bushi")
  if #mark ~= 4 then mark = default_suits end
  return mark[idx]
end

skill:addAcquireEffect(function(self, player, is_start)
  player.room:setPlayerMark(player, "@tj252__bushi", table.simpleClone(default_suits))
end)

skill:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, "@tj252__bushi", 0)
end)

-- Effect 1: no times limit for the first suit.
skill:addEffect("targetmod", {
  bypass_times = function(self, player, skill_, scope, card)
    return player:hasSkill(skill.name) and card and card:getSuitString(true) == getSuit(player, 1)
  end,
})

skill:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.card:getSuitString(true) == getSuit(player, 1)
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

-- Effect 2: draw two cards when using / responding with a card of the second suit.
local draw_spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.card:getSuitString(true) == getSuit(player, 2)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, skill.name)
  end,
}
skill:addEffect(fk.CardUsing, draw_spec)
skill:addEffect(fk.CardResponding, draw_spec)

-- Effect 3: gain a card of the fourth suit when targeted by a card of the third suit / at the finish phase.
local function gainCard(player)
  local room = player.room
  local suit = string.sub(getSuit(player, 4), 5)
  local ids = room:getCardsFromPileByRule(".|.|" .. suit, 1, "allPiles")
  if #ids > 0 then
    room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, skill.name, nil, true, player)
  end
end

skill:addEffect(fk.TargetConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.card:getSuitString(true) == getSuit(player, 3)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    gainCard(player)
  end,
})

skill:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      (player.phase == Player.Finish or player.phase == Player.Start)
  end,
  on_cost = function(self, event, target, player, data)
    if player.phase == Player.Finish then return true end
    return player.room:askToSkillInvoke(player, {
      skill_name = skill.name,
      prompt = "#tj252__bushi-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player.phase == Player.Finish then
      gainCard(player)
      return
    end
    -- Start phase: redistribute the four suits.
    local rest = table.simpleClone(default_suits)
    local result = {}
    for i = 1, 3 do
      local choice = room:askToChoice(player, {
        choices = rest,
        skill_name = skill.name,
        prompt = "#tj252__bushi" .. i,
      })
      table.insert(result, choice)
      table.removeOne(rest, choice)
    end
    table.insert(result, rest[1])
    room:setPlayerMark(player, "@tj252__bushi", result)
  end,
})

return skill
