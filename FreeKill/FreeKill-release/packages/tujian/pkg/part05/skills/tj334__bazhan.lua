-- 樊玉凤 (tj334__fanyufeng) / 把盏 (tj334__bazhan)
-- adapted from tenyear/pkg/tenyear_huicui/skills/bazhan.lua (FreeKill community package, GPL-3.0)

local tj334__bazhan = fk.CreateSkill {
  name = "tj334__bazhan",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj334__bazhan"] = "把盏",
  [":tj334__bazhan"] = "转换技，出牌阶段限一次，①你可以交给一名其他角色至多两张手牌；②你可以获得一名其他角色的至多两张手牌。然后若这些牌中包括【酒】或♥牌，你可以令获得牌的角色复原武将牌并视为使用一张【桃】。",

  ["#tj334__bazhan-yang"] = "把盏：交给一名其他角色至多两张手牌",
  ["#tj334__bazhan-yin"] = "把盏：获得一名其他角色至多两张手牌",
  ["#tj334__bazhan-support"] = "把盏：你可以令 %dest 复原武将牌并视为使用一张【桃】",

}

tj334__bazhan:addEffect("active", {
  anim_type = "switch",
  prompt = function (self, player)
    return "#tj334__bazhan-"..player:getSwitchSkillState(tj334__bazhan.name, false, true)
  end,
  min_card_num = function (self, player)
    return (player:getSwitchSkillState(tj334__bazhan.name, false) == fk.SwitchYang) and 1 or 0
  end,
  max_card_num = function (self, player)
    return (player:getSwitchSkillState(tj334__bazhan.name, false) == fk.SwitchYang) and 2 or 0
  end,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tj334__bazhan.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < self:getMaxCardNum(player) and table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected_cards >= self:getMinCardNum(player) and #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local isYang = player:getSwitchSkillState(tj334__bazhan.name, true) == fk.SwitchYang

    local cards = effect.cards
    if isYang then
      room:obtainCard(target, cards, false, fk.ReasonGive, player, tj334__bazhan.name)
    elseif not isYang and not target:isKongcheng() then
      cards = room:askToChooseCards(player, {
        skill_name = tj334__bazhan.name,
        min = 1,
        max = 2,
        target = target,
        flag = "h",
      })
      room:obtainCard(player, cards, false, fk.ReasonPrey, player, tj334__bazhan.name)
      target = player
    end
    if not player.dead and not target.dead and
      table.find(cards, function (id)
        return Fk:getCardById(id).name == "analeptic" or Fk:getCardById(id).suit == Card.Heart
      end) then
      if room:askToSkillInvoke(player, {
        skill_name = tj334__bazhan.name,
        prompt = "#tj334__bazhan-support::"..target.id,
      }) then
        -- restore the general card (face up, unchained), then virtually use a peach
        if not target.faceup then
          target:turnOver()
        end
        if target.chained and not target.dead then
          target:setChainState(false)
        end
        if not target.dead and target:isWounded() then
          local peach = Fk:cloneCard("peach")
          peach.skillName = tj334__bazhan.name
          if not target:prohibitUse(peach) and not target:isProhibited(target, peach) then
            room:useVirtualCard("peach", nil, target, target, tj334__bazhan.name)
          end
        end
      end
    end
  end,
})

-- AI: yang - give 1 cheap card (2 if hand is big) to the neediest friend, a ♥/酒 if they are hurt;
-- yin - take 2 hand cards from the enemy with the most. Support only friends who need it.
local function bazhanHeal(id)
  local c = Fk:getCardById(id)
  return c.name == "analeptic" or c.suit == Card.Heart
end

tj334__bazhan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local targets = table.filter(ai.room:getOtherPlayers(player, false), function(p) return not p.dead end)
    if player:getSwitchSkillState(self.skill_name, false) == fk.SwitchYang then
      local hand = table.simpleClone(player:getCardIds("h"))
      if #hand == 0 then return end
      ai:sortCards(hand, "keep_value")
      local to
      for _, p in ipairs(targets) do
        if ai:isFriend(p) and (not to or p.hp < to.hp or (p.hp == to.hp and p:getHandcardNum() < to:getHandcardNum())) then
          to = p
        end
      end
      if not to then return end
      local cards = { hand[1] }
      if to:isWounded() or not to.faceup then
        local h = table.find(hand, bazhanHeal)
        if h then cards = { h } end
      end
      if #hand > 4 then
        local extra = table.find(hand, function(id) return not table.contains(cards, id) end)
        if extra then table.insert(cards, extra) end
      end
      return { cards, { to } }, 50
    else
      local to, n = nil, 0
      for _, p in ipairs(targets) do
        if ai:isEnemy(p) and p:getHandcardNum() > n then to, n = p, p:getHandcardNum() end
      end
      if not to then return end
      return { {}, { to } }, 80
    end
  end,
})

tj334__bazhan:addAI(Fk.Ltk.AI.newChooseCardsStrategy {
  choose_cards = function(self, ai)
    local ids = {}
    for _, pile in ipairs(ai.data.data) do
      for _, id in ipairs(pile[2]) do
        if #ids < (ai.data.extra_data.max or 2) then table.insert(ids, id) end
      end
    end
    return ids, 1
  end,
})

tj334__bazhan:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to and ai:isFriend(to) and (to:isWounded() or not to.faceup or to.chained) or false
  end,
})

return tj334__bazhan
