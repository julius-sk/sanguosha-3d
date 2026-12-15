-- General: 武陆逊 (tj197__wuluxun)
-- Skill: 儒贤 (tj197__ruxian)
-- adapted from tenyear/pkg/tenyear_sp/skills/ruxian.lua

local ruxian = fk.CreateSkill{
  name = "tj197__ruxian",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj197__ruxian"] = "儒贤",
  [":tj197__ruxian"] = "限定技，出牌阶段，你可以将“彰才”中的“点数为8的牌”改为“任意牌”直到你的下个回合开始。",

  ["#tj197__ruxian"] = "儒贤：令“彰才”可以展示任意牌，直到你的下个回合开始",
  ["@@tj197__ruxian"] = "儒贤",
}

ruxian:addEffect("active", {
  anim_type = "special",
  prompt = "#tj197__ruxian",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(ruxian.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    room:setPlayerMark(effect.from, "@@tj197__ruxian", 1)
  end,
})

ruxian:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj197__ruxian") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj197__ruxian", 0)
  end,
})

-- AI：出牌阶段手牌≥3时尽早发动（直到下回合开始，每次用牌/打出都能按类别摸牌）
ruxian:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 10,
  think = function(self, ai)
    if ai.player:hasSkill("tj197__zhangcai") and ai.player:getHandcardNum() >= 3 then
      return { {}, {} }, 100
    end
  end,
})

return ruxian
