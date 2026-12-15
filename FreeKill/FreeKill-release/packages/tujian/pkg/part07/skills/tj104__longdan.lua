-- General: 界赵云 (tj104__jiezhaoyun) / Skill: 龙胆 (tj104__longdan)
-- adapted from ol/pkg/ol_ex/skills/longdan.lua (FreeKill community package, GPL-3.0)
local longdan = fk.CreateSkill {
  name = "tj104__longdan",
}

Fk:loadTranslationTable{
  ["tj104__longdan"] = "龙胆",
  [":tj104__longdan"] = "你可以将一张【杀】当【闪】、【闪】当【杀】、【酒】当【桃】、【桃】当【酒】使用或打出。",

  ["#tj104__longdan-viewas"] = "龙胆：将一张【杀】当【闪】、【闪】当【杀】、【酒】当【桃】、【桃】当【酒】使用或打出",

}

longdan:addEffect("viewas", {
  pattern = "slash,jink,peach,analeptic",
  prompt = "#tj104__longdan-viewas",
  handly_pile = true,
  filter_pattern = function (self, player, card_name)
    local vs_pattern = {
      max_num = 1,
      min_num = 1,
      pattern = "slash,jink,peach,analeptic",
    }
    if card_name == "slash" then
      vs_pattern.pattern = "jink"
    elseif card_name == "jink" then
      vs_pattern.pattern = "slash"
    elseif card_name == "peach" then
      vs_pattern.pattern = "analeptic"
    elseif card_name == "analeptic" then
      vs_pattern.pattern = "peach"
    end
    return vs_pattern
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local _c = Fk:getCardById(cards[1])
    local c
    if _c.trueName == "slash" then
      c = Fk:cloneCard("jink")
    elseif _c.name == "jink" then
      c = Fk:cloneCard("slash")
    elseif _c.name == "peach" then
      c = Fk:cloneCard("analeptic")
    elseif _c.name == "analeptic" then
      c = Fk:cloneCard("peach")
    else
      return nil
    end
    c.skillName = longdan.name
    c:addSubcard(cards[1])
    return c
  end,
})


-- AI (batch3): play phase: 闪 as 杀 when holding 2+ 闪 or hp >= 3; 酒 as 桃 when wounded. Responses: engine default.
longdan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local jinks = #table.filter(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "jink" end)
    local best, best_val = nil, 0
    for _, id in ipairs(ai:getEnabledCards()) do
      local name = Fk:getCardById(id).trueName
      if name == "analeptic" and player:isWounded() then
        return { { id }, {} }, 200
      elseif name == "jink" and (jinks >= 2 or player.hp >= 3) then
        ai:selectCard(id, true)
        local card = ai:getSelectedCard()
        if card then
          for targets in self:searchTargetSelections(ai) do
            if #targets > 0 then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = player, tos = targets, card = card }
              end)
              if v > best_val then best, best_val = { { id }, targets }, v end
            end
          end
        end
        ai:unSelectAllTargets()
        ai:selectCard(id, false)
      end
    end
    return best, best_val
  end,
})

return longdan
