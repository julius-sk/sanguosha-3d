-- 赵俨 (tj057__zhaoyan) / 抚宁 (tj057__funing)
-- adapted from tenyear/pkg/tenyear_huicui/skills/funing.lua (FreeKill community package, GPL-3.0)

local tj057__funing = fk.CreateSkill {
  name = "tj057__funing",
}

Fk:loadTranslationTable{
  ["tj057__funing"] = "抚宁",
  [":tj057__funing"] = "当你使用一张牌时，你可以摸两张牌然后弃置X张牌（X为此技能本回合发动次数）。",

  ["#tj057__funing-invoke"] = "抚宁：你可以摸两张牌，然后弃置%arg张牌",

}

tj057__funing:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(tj057__funing.name)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj057__funing.name,
      prompt = "#tj057__funing-invoke:::"..player:usedSkillTimes(tj057__funing.name, Player.HistoryTurn) + 1,
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, tj057__funing.name)
    if player.dead then return end
    local n = player:usedSkillTimes(tj057__funing.name, Player.HistoryTurn)
    player.room:askToDiscard(player, {
      min_num = n,
      max_num = n,
      include_equip = true,
      skill_name = tj057__funing.name,
      cancelable = false,
    })
  end,
})

-- AI：本回合第 1 次（摸二弃一，净赚一张）和第 2 次（摸二弃二，换牌）发动，之后不再发动
tj057__funing:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local n = ai.player:usedSkillTimes(self.skill_name, Player.HistoryTurn)
    return n == 0 or (n == 1 and not ai.player:isNude())
  end,
})

-- 弃最不值钱的牌
tj057__funing:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, data.min_num + 1), 0
  end,
})

return tj057__funing
