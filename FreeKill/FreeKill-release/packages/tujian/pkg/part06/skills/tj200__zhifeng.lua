-- General: tj200__weisunce (威孙策)  Skill: tj200__zhifeng (猘锋)
-- adapted from tenyear/tenyear_wei/skills/zhifeng.lua
local zhifeng = fk.CreateSkill {
  name = "tj200__zhifeng",
}

Fk:loadTranslationTable{
  ["tj200__zhifeng"] = "猘锋",
  [":tj200__zhifeng"] = "每回合限X次（X为游戏人数），若你的手牌数：大于体力值，你可将至少一张黑色牌当无次数限制的【酒】使用；小于体力值，你可将一张红色牌当无距离限制的【杀】使用或打出，然后将手牌摸至体力上限；等于体力值，你可将至少一张牌当【决斗】对至多两名角色使用。",

  ["#tj200__zhifeng-analeptic"] = "猘锋：你可将至少一张黑色牌当无次数限制的【酒】使用",
  ["#tj200__zhifeng-duel"] = "猘锋：你可将至少一张牌当【决斗】对至多两名目标使用",
  ["#tj200__zhifeng-slash"] = "猘锋：你可将一张红色牌当无距离限制的【杀】使用或打出，然后将手牌摸至体力上限",

}

zhifeng:addEffect("viewas", {
  pattern = "analeptic,slash,duel",
  prompt = function(self, player)
    local prompt = "#tj200__zhifeng-analeptic"
    local handcardNum = player:getHandcardNum()
    if handcardNum == player.hp then
      prompt = "#tj200__zhifeng-duel"
    elseif handcardNum < player.hp then
      prompt = "#tj200__zhifeng-slash"
    end

    return prompt
  end,
  handly_pile = true,
  times = function(self, player)
    return #Fk:currentRoom().players - player:usedSkillTimes(zhifeng.name)
  end,
  filter_pattern = function(self, player, cardName)
    local vsPattern = {
      max_num = 999,
      min_num = 1,
      pattern = ".",
    }

    local handcardNum = player:getHandcardNum()
    if handcardNum > player.hp then
      vsPattern.pattern = ".|.|black"
    elseif handcardNum < player.hp then
      vsPattern.max_num = 1
      vsPattern.pattern = ".|.|red"
    end
    return vsPattern
  end,
  view_as = function(self, player, cards)
    local handcardNum = player:getHandcardNum()
    if (handcardNum < player.hp and #cards ~= 1) or #cards < 1 then
      return
    end

    local card
    if handcardNum > player.hp then
      card = Fk:cloneCard("analeptic")
    elseif handcardNum == player.hp then
      card = Fk:cloneCard("duel")
    else
      card = Fk:cloneCard("slash")
    end
    card.skillName = zhifeng.name
    card:addSubcards(cards)
    return card
  end,
  before_use = function(self, player, use)
    if use.card.name == "analeptic" then
      use.extraUse = true
    elseif use.card.trueName == "slash" then
      use.extra_data = use.extra_data or {}
      use.extra_data.zhifengSlash = true
    end
  end,
  after_use = function(self, player, use)
    if not (use.extra_data or {}).zhifengSlash then
      return
    end

    local drawNum = player.maxHp - player:getHandcardNum()
    if drawNum > 0 then
      player:drawCards(drawNum, zhifeng.name)
    end
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(zhifeng.name) < #Fk:currentRoom().players
  end,
  enabled_at_response = function(self, player, response)
    if player:usedSkillTimes(zhifeng.name) >= #Fk:currentRoom().players then
      return false
    end

    local judgeResponse = not response
    local handcardNum = player:getHandcardNum()
    local cardName = "analeptic"
    if handcardNum == player.hp then
      cardName = "duel"
    elseif handcardNum < player.hp then
      cardName = "slash"
      judgeResponse = true
    end

    if not judgeResponse then return false end
    -- games 2026-12-13: while the engine sets up a response request (AI side), getViewAsCardNames can hit
    -- Player:canUseOrResponseInCurrent with no request handler yet (player.lua "index nil 'handler'").
    -- Guard it; if the check cannot run, leave the button enabled (view_as still decides the card).
    local ok, names = pcall(player.getViewAsCardNames, player, zhifeng.name, { cardName })
    return not ok or #names > 0
  end,
})

zhifeng:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card.trueName == "analeptic" and table.contains(card.skillNames, zhifeng.name)
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and card.trueName == "slash" and table.contains(card.skillNames, zhifeng.name)
  end,
  extra_target_func = function(self, player, skill, card)
    if card and card.name == "duel" and table.contains(card.skillNames, zhifeng.name) then
      return 1
    end
  end,
})

-- AI (batch3): play phase (and 威靖's askToUseActiveSkill): one cheap card as slash (+draw to max hp) / duel, or a
-- black non-slash card as 酒 when holding a slash. Other responses: engine default (§2.9a).
zhifeng:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" and ai.command ~= "AskForUseActiveSkill" then return nil end
    local player = ai.player
    local h, hp = player:getHandcardNum(), player.hp
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if #cards == 0 then return nil end
    if h > hp then
      if ai.command ~= "PlayCard" or player.drank > 0 or not table.find(player:getCardIds("h"), function(id)
        return Fk:getCardById(id).trueName == "slash"
      end) then return nil end
      for _, id in ipairs(cards) do
        if Fk:getCardById(id).trueName ~= "slash" then return { { id }, {} }, 10 end
      end
      return nil
    end
    local bonus = h < hp and math.max(0, player.maxHp - h + 1) * 30 or 0
    local best, best_val = nil, 0
    for i = 1, math.min(2, #cards) do
      local id = cards[i]
      ai:selectCard(id, true)
      local card = ai:getSelectedCard()
      if card then
        for targets in self:searchTargetSelections(ai) do
          if #targets > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = player, tos = targets, card = card }
            end) + bonus
            if v > best_val then best, best_val = { { id }, targets }, v end
          end
        end
      end
      ai:unSelectAllTargets()
      ai:selectCard(id, false)
    end
    return best, best_val
  end,
})

return zhifeng
