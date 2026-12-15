-- General: 谋曹植 (tj024__moucaozhi)
-- Skill: 酒诗 (tj024__jiushi)
-- adapted from yj/pkg/yj2011/skills/jiushi.lua

local jiushi = fk.CreateSkill{
  name = "tj024__jiushi",
}

Fk:loadTranslationTable{
  ["tj024__jiushi"] = "酒诗",
  [":tj024__jiushi"] = "当你需要使用【酒】时，若你的武将牌正面朝上，你可以翻面，视为使用一张【酒】；当你受到伤害后，若你的武将牌背面朝上且你的武将牌于你受到伤害时背面朝上，你可以翻面；当你使用【酒】后，你使用【杀】的次数上限+1直到你的回合结束。",

  ["#tj024__jiushi"] = "酒诗：你可以翻面，视为使用一张【酒】",
  ["#tj024__jiushi-turnover"] = "酒诗：你可以将武将牌翻回正面",
  ["@tj024__jiushi"] = "酒诗 杀+",
}

jiushi:addEffect("viewas", {
  anim_type = "support",
  prompt = "#tj024__jiushi",
  pattern = "analeptic",
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {},
  },
  card_filter = Util.FalseFunc,
  before_use = function(self, player)
    player:turnOver()
  end,
  view_as = function(self, player)
    local c = Fk:cloneCard("analeptic")
    c.skillName = jiushi.name
    return c
  end,
  enabled_at_play = function(self, player)
    return player.faceup
  end,
  enabled_at_response = function(self, player, response)
    return player.faceup and not response
  end,
})

jiushi:addEffect(fk.Damaged, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiushi.name) and
      (data.extra_data or {}).tj024__jiushi_check and not player.faceup
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jiushi.name,
      prompt = "#tj024__jiushi-turnover",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:turnOver()
  end,
})

jiushi:addEffect(fk.DamageInflicted, {
  can_refresh = function(self, event, target, player, data)
    return target == player and not player.faceup
  end,
  on_refresh = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj024__jiushi_check = true
  end,
})

-- after using an analeptic: slash limit +1 until the end of own turn
jiushi:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiushi.name) and data.card.trueName == "analeptic"
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj024__jiushi", 1)
  end,
})

jiushi:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@tj024__jiushi") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj024__jiushi", 0)
  end,
})

jiushi:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope)
    if skill.trueName == "slash_skill" and scope == Player.HistoryPhase then
      return player:getMark("@tj024__jiushi")
    end
  end,
})

-- AI：翻面代价很大（约一个回合），出牌阶段只在「手里有能用的【杀】、攻击范围内有体力≤2的敌人」时
-- 翻面喝酒抢击杀；濒死时能喝就喝（目前引擎在求桃时不考虑转化技，写上备用）。背面朝上受伤后总是翻回来。
jiushi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    if not player.faceup then return nil end
    if player.dying then return { {}, {} }, 1000 end
    if ai.command ~= "PlayCard" or player.drank > 0 then return nil end
    if not player:canUse(Fk:cloneCard("analeptic")) then return nil end
    local slash = table.find(player:getCardIds("h"), function(id)
      local c = Fk:getCardById(id)
      return c.trueName == "slash" and player:canUse(c)
    end)
    if not slash then return nil end
    local prey = table.find(ai.room:getOtherPlayers(player, false), function(p)
      return ai:isEnemy(p) and p.hp <= 2 and player:inMyAttackRange(p)
    end)
    if not prey then return nil end
    return { {}, {} }, 50
  end,
})

jiushi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return jiushi
