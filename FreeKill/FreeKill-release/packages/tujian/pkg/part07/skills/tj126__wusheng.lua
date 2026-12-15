-- General: 界关兴&张苞 (tj126__jieguanxingzhangbao) / Skill: 武圣 (tj126__wusheng)
-- adapted from standard_ex/pkg/general/skills/wusheng.lua (FreeKill community package, GPL-3.0)
Fk:loadTranslationTable{
  ["tj126__wusheng"] = "武圣",
  [":tj126__wusheng"] = "你可以将一张红色牌当【杀】使用或打出；你使用♦【杀】无距离限制。",

  ["#tj126__wusheng"] = "武圣：你可以将红色牌当【杀】使用或打出",

}

local wusheng = fk.CreateSkill{
  name = "tj126__wusheng",
}

wusheng:addEffect("viewas", {
  anim_type = "offensive",
  mute_card = true,
  pattern = "slash",
  prompt = "#tj126__wusheng",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|red",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("slash")
    c.skillName = wusheng.name
    c:addSubcard(cards[1])
    return c
  end,
})

wusheng:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card)
    return player:hasSkill(wusheng.name) and card and card:matchVSPattern("slash|.|diamond")
  end
})

-- AI (batch3): a cheap red card (not 桃) as 杀 in the play phase; responses use the engine default.
wusheng:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    ai:sortCards(cards, "keep_value")
    local best, best_val = nil, 0
    for i = 1, math.min(2, #cards) do
      local id = cards[i]
      ai:selectCard(id, true)
      local card = ai:getSelectedCard()
      if card then
        for targets in self:searchTargetSelections(ai) do
          if #targets > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = ai.player, tos = targets, card = card }
            end) - ai:getCardValue(id, "keep_value") / 10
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

return wusheng
