-- General: tj175__huangwudie (黄舞蝶)  Skill: 狩星
-- adapted from tenyear/pkg/tenyear_huicui/skills/shouxing.lua (FreeKill community package, GPL-3.0)

local tj175__shouxing = fk.CreateSkill {
  name = "tj175__shouxing",
}

Fk:loadTranslationTable{
  ["tj175__shouxing"] = "狩星",
  [":tj175__shouxing"] = "你可以将X张牌当一张不计次数的【杀】对一名攻击范围外的角色使用（X为你计算与该角色的距离）并获得一点护甲。",

  ["#tj175__shouxing"] = "狩星：将任意张牌当一张不计次数的【杀】对一名攻击范围外、距离为牌数的角色使用",

}

tj175__shouxing:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#tj175__shouxing",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = math.huge,
    pattern = ".",
  },
  card_filter = Util.TrueFunc,
  view_as = function(self, player, cards)
    if #cards == 0 then return end
    local card = Fk:cloneCard("slash")
    card.skillName = tj175__shouxing.name
    card:addSubcards(cards)
    return card
  end,
  before_use = function (self, player, use)
    use.extraUse = true
    -- 牌面比官方多出的效果：获得一点护甲
    player.room:changeShield(player, 1)
  end,
  enabled_at_response = function(self, player, response)
    return not response
  end,
})

tj175__shouxing:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return card and table.contains(card.skillNames, tj175__shouxing.name) and from and #card.subcards ~= 0 and
      (from:distanceTo(to) ~= #card.subcards or from:inMyAttackRange(to))
  end,
})

tj175__shouxing:addEffect("targetmod", {
  bypass_distances = function(self, player, skillName, card)
    return skillName.trueName == "slash_skill" and card and
      table.contains(card.skillNames, tj175__shouxing.name)
  end,
  bypass_times = function(self, player, skillName, scope, card)
    return skillName.trueName == "slash_skill" and scope == Player.HistoryPhase and card and
      table.contains(card.skillNames, tj175__shouxing.name)
  end,
})

-- 出牌阶段：对攻击范围外、距离 <= 2 的敌人，用距离张最便宜的手牌当【杀】（还得 1 点护甲）
tj175__shouxing:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local cards = table.filter(ai:getEnabledCards(), function(id) return table.contains(player:getCardIds("h"), id) end)
    ai:sortCards(cards, "keep_value")
    local best, best_val = nil, 0
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      local d = player:distanceTo(p)
      if ai:isEnemy(p) and not player:inMyAttackRange(p) and d >= 1 and d <= 2 and #cards >= d + 1 then
        local subs = table.slice(cards, 1, d + 1)
        local card = Fk:cloneCard("slash")
        card.skillName = self.skill_name
        card:addSubcards(subs)
        if player:canUseTo(card, p) then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = player, tos = { p }, card = card }
          end) - 40 * d
          if v > best_val then best, best_val = { subs, { p } }, v end
        end
      end
    end
    return best, best_val
  end,
})

return tj175__shouxing
