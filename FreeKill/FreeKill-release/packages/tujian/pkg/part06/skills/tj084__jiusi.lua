-- General: tj084__liujinliupei (刘衿&刘佩)  Skill: tj084__jiusi (纠思)
-- adapted from tenyear/tenyear_huicui/skills/jiusi.lua
local jiusi = fk.CreateSkill{
  name = "tj084__jiusi",
}

Fk:loadTranslationTable{
  ["tj084__jiusi"] = "纠思",
  [":tj084__jiusi"] = "每回合限一次，你可以翻面，然后视为使用一张基本牌。",

  ["#tj084__jiusi"] = "纠思：你可以翻面，视为使用一张基本牌",
}

jiusi:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = "#tj084__jiusi",
  card_filter = Util.FalseFunc,
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(jiusi.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = jiusi.name
    return card
  end,
  before_use = function(self, player, use)
    player:turnOver()
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(jiusi.name, Player.HistoryTurn) == 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and player:usedSkillTimes(jiusi.name, Player.HistoryTurn) == 0
  end,
})

-- AI: try every allowed basic card name; the turn-over is counted in, so it fires when we are face down
-- (turning back up is a gain) or when the card is worth more than a skipped turn
jiusi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(ai.player)
    if not spec then return end
    local player = ai.player
    local turn = ai:getBenefitOfEvents(function(logic) logic:turnOver(player) end)
    local best, best_val = nil, 0
    for _, name in ipairs(spec.choices or {}) do
      ai.handler:update("Interaction", "1", "update", name)
      local card = ai:getSelectedCard()
      if card then
        for targets in self:searchTargetSelections(ai) do
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = player, tos = targets, card = card }
          end) + turn
          if v > best_val then best, best_val = { {}, targets, name }, v end
        end
        ai:unSelectAllTargets()
      end
    end
    if best then ai.handler:update("Interaction", "1", "update", best[3]) end
    return best, best_val
  end,
})

return jiusi
