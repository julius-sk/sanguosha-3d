-- General: 界关兴&张苞 (tj126__jieguanxingzhangbao) / Skill: 父魂 (tj126__fuhun)
-- adapted from ol/pkg/ol_exyj/skills/fuhun.lua (FreeKill community package, GPL-3.0)
local fuhun = fk.CreateSkill {
  name = "tj126__fuhun",
  related_skills = { "tj126__wusheng", "tj126__paoxiao" },
}

Fk:loadTranslationTable{
  ["tj126__fuhun"] = "父魂",
  [":tj126__fuhun"] = "你可将两张牌当【杀】使用或打出。当你使用转化的【杀】指定一名角色为目标后，该角色只能使用与此【杀】颜色相同的手牌响应。当你于出牌阶段内使用【杀】造成伤害后，你本回合拥有技能“武圣”和“咆哮”。",

  ["#tj126__fuhun"] = "父魂：将两张牌当【杀】使用或打出",

}

fuhun:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#tj126__fuhun",
  pattern = "slash",
  handly_pile = true,
  filter_pattern = {
    min_num = 2,
    max_num = 2,
    pattern = ".",
  },
  view_as = function(self, player, cards)
    if #cards ~= 2 then return end
    local c = Fk:cloneCard("slash")
    c.skillName = fuhun.name
    c:addSubcards(cards)
    return c
  end,
})

fuhun:addEffect(fk.Damage, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuhun.name) and
      data.card and data.card.trueName == "slash" and player.phase == Player.Play
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skills = {}
    for _, skill_name in ipairs({ "tj126__wusheng", "tj126__paoxiao" }) do
      if not player:hasSkill(skill_name, true) then
        table.insert(skills, skill_name)
      end
    end
    if #skills > 0 then
      room:handleAddLoseSkills(player, table.concat(skills, "|"))
      room.logic:getCurrentEvent():findParent(GameEvent.Turn):addCleaner(function()
        room:handleAddLoseSkills(player, "-"..table.concat(skills, "|-"))
      end)
    end
  end,
})

fuhun:addEffect(fk.AskForCardUse, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(fuhun.name) and data.eventData and data.eventData.from == player and
      data.eventData.card.trueName == "slash" and data.eventData.card:isConverted()
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraData = data.extraData or {}
    data.extraData.tj126__fuhun = true
    player.room:setBanner(fuhun.name, data.eventData.card.color)
  end,
})

fuhun:addEffect(fk.AfterAskForCardUse, {
  can_refresh = function(self, event, target, player, data)
    return data.eventData and data.eventData.from == player and
      data.extraData and data.extraData.tj126__fuhun
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setBanner(fuhun.name, nil)
  end,
})

fuhun:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    local color = Fk:currentRoom():getBanner(fuhun.name)
    if card and color then
      local ids = Card:getIdList(card)
      return #ids == 0 or card.color ~= color or card.color == Card.NoColor or
        table.find(ids, function (id)
          return not table.contains(player:getCardIds("h"), id)
        end)
    end
  end,
  prohibit_response = function(self, player, card)
    local color = Fk:currentRoom():getBanner(fuhun.name)
    if card and color then
      local ids = Card:getIdList(card)
      return #ids == 0 or card.color ~= color or card.color == Card.NoColor or
        table.find(ids, function (id)
          return not table.contains(player:getCardIds("h"), id)
        end)
    end
  end,
})

-- AI (batch3): play phase only, two cheapest cards as 杀 when holding >= 4 cards; responses use the engine default.
fuhun:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" or ai.player:getHandcardNum() < 4 then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if #cards < 2 then return nil end
    ai:selectCard(cards[1], true)
    ai:selectCard(cards[2], true)
    local card = ai:getSelectedCard()
    local best, best_val = nil, 0
    if card then
      for targets in self:searchTargetSelections(ai) do
        if #targets > 0 then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = ai.player, tos = targets, card = card }
          end) - 60
          if v > best_val then best, best_val = { { cards[1], cards[2] }, targets }, v end
        end
      end
    end
    ai:unSelectAllTargets()
    ai:selectCard(cards[2], false)
    ai:selectCard(cards[1], false)
    return best, best_val
  end,
})

return fuhun
