-- General: 花鬘 (tj151__huaman) / Skill: 蛮嗣 (tj151__mansi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/mansi.lua (FreeKill community package, GPL-3.0)
local tj151__mansi = fk.CreateSkill {
  name = "tj151__mansi",
}

Fk:loadTranslationTable{
  ["tj151__mansi"] = "蛮嗣",
  [":tj151__mansi"] = "出牌阶段限一次，你可以将所有手牌当【南蛮入侵】使用；当一名角色受到【南蛮入侵】的伤害后，你摸一张牌。",

  ["#tj151__mansi"] = "蛮嗣：你可以将所有手牌当【南蛮入侵】使用",
  ["@tj151__mansi"] = "蛮嗣",

}

tj151__mansi:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#tj151__mansi",
  filter_pattern = function (self, player, card_name, selected)
    local cards = player:getCardIds("h")
    local n = #cards
    if n > 0 then
      return {
        min_num = n,
        max_num = n,
        pattern = ".|.|.|hand",
        subcards = cards
      }
    end
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    local card = Fk:cloneCard("savage_assault")
    card:addSubcards(player:getCardIds("h"))
    card.skillName = tj151__mansi.name
    return card
  end,
  enabled_at_play = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
})

tj151__mansi:addEffect(fk.Damaged, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj151__mansi.name) and data.card and data.card.trueName == "savage_assault"
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, tj151__mansi.name)
    if player:hasSkill("tj151__zhanyuan", true) and player:usedSkillTimes("tj151__zhanyuan", Player.HistoryGame) == 0 then
      room:addPlayerMark(player, "@tj151__mansi", 1)
    end
  end,
})

tj151__mansi:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tj151__mansi", 0)
end)

-- AI: dump a small hand (no peach) as 【南蛮入侵】 when it hurts the enemies more than my team
tj151__mansi:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 0.5,
  think = function(self, ai)
    local hand = ai.player:getCardIds("h")
    if #hand == 0 or #hand > 3 or table.find(hand, function(id) return Fk:getCardById(id).trueName == "peach" end) then
      return
    end
    local card = ai:getSelectedCard()
    if not card then return end
    local v = ai:getBenefitOfEvents(function(logic)
      logic:useCard { from = ai.player, tos = {}, card = card }
    end) - 40 * (#hand - 1)
    if v > 0 then return { {}, {} }, v end
  end,
})

return tj151__mansi
