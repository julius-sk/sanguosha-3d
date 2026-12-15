-- General: tj148__zhaoxiang (赵襄)  Skill: tj148__fanghun (芳魂)
-- adapted from tenyear/tenyear_sp/skills/fanghun.lua
local fanghun = fk.CreateSkill {
  name = "tj148__fanghun",
}

Fk:loadTranslationTable{
  ["tj148__fanghun"] = "芳魂",
  [":tj148__fanghun"] = "当你使用【杀】指定目标后或成为【杀】的目标后，你获得1枚“梅影”标记；你可以弃1枚“梅影”标记来发动“龙胆”并摸一张牌。",

  ["@tj148__meiying"] = "梅影",
  ["#tj148__fanghun"] = "芳魂：你可以移去1个“梅影”标记，发动〖龙胆〗并摸一张牌",

}

fanghun:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tj148__meiying", 0)
end)

fanghun:addEffect("viewas", {
  pattern = "slash,jink",
  prompt = "#tj148__fanghun",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  card_filter = function(self, player, to_select, selected)
    if #selected == 1 then return false end
    local card = Fk:getCardById(to_select)
    if card.trueName == "slash" then
      return #player:getViewAsCardNames(fanghun.name, {"jink"}, {to_select}) > 0
    elseif card.name == "jink" then
      return #player:getViewAsCardNames(fanghun.name, {"slash"}, {to_select}) > 0
    end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local _c = Fk:getCardById(cards[1])
    local c
    if _c.trueName == "slash" then
      c = Fk:cloneCard("jink")
    elseif _c.name == "jink" then
      c = Fk:cloneCard("slash")
    end
    c.skillNames = c.skillNames or {}
    table.insert(c.skillNames, fanghun.name)
    table.insert(c.skillNames, "longdan")
    c:addSubcard(cards[1])
    return c
  end,
  before_use = function(self, player)
    player.room:removePlayerMark(player, "@tj148__meiying", 1)
  end,
  after_use = function (self, player, use)
    if not player.dead then
      player:drawCards(1, fanghun.name)
    end
  end,
  enabled_at_play = function(self, player)
    return player:getMark("@tj148__meiying") > 0
  end,
  enabled_at_response = function(self, player, response)
    return player:getMark("@tj148__meiying") > 0
  end,
})

fanghun:addEffect(fk.TargetSpecified, {
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(fanghun.name) and data.card.trueName == "slash" and data.firstTarget
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj148__meiying", 1)
  end,
})
fanghun:addEffect(fk.TargetConfirmed, {
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(fanghun.name) and data.card.trueName == "slash"
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj148__meiying", 1)
  end,
})

-- AI (play phase only): turn a 【闪】 into a 【杀】 on the best target; the skill draws a card back.
-- Engine limit: jink requests ignore view-as skills, so 杀→闪 is never chosen by the AI. Outside PlayCard,
-- selecting a card for a filter_pattern view-as touches ClientInstance (absent on a real server) -> stay out.
fanghun:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local best, best_val = nil, 0
    for _, id in ipairs(ai:getEnabledCards()) do
      ai:selectCard(id, true)
      local card = ai:getSelectedCard()
      if card and card.trueName == "slash" then
        for targets in self:searchTargetSelections(ai) do
          if #targets > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = ai.player, tos = targets, card = card }
              logic:drawCards(ai.player, 1, self.skill_name)
            end) - ai:getCardValue(id, "keep_value") / 5
            if v > best_val then best, best_val = { { id }, targets }, v end
          end
        end
        ai:unSelectAllTargets()
      end
      ai:selectCard(id, false)
    end
    return best, best_val
  end,
})

return fanghun
