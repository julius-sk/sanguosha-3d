-- General: 谋刘备 (tj094__mouliubei) / Skill: 章武
-- 原创实现。判断：可以弃 0 枚“仁望”（只为获得后半段效果）；「直到你脱离濒死状态」= 你下一次濒死结算结束且存活。
local zhangwu = fk.CreateSkill {
  name = "tj094__zhangwu",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj094__zhangwu"] = "章武",
  [":tj094__zhangwu"] = "限定技，出牌阶段，你可以弃任意枚“仁望”并摸等量张牌，然后“仁德”失效直到你脱离濒死状态，本回合你使用基本牌无距离次数限制。",

  ["#tj094__zhangwu"] = "章武：弃任意枚“仁望”并摸等量张牌，“仁德”失效直到你脱离濒死，本回合基本牌无距离次数限制",
  ["@@tj094__zhangwu"] = "章武",
  ["@@tj094__zhangwu-turn"] = "章武",
}

zhangwu:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#tj094__zhangwu",
  card_num = 0,
  target_num = 0,
  interaction = function(self, player)
    local n = player:getMark("@tj094__renwang")
    local choices = {}
    for i = n, 0, -1 do table.insert(choices, tostring(i)) end
    return UI.ComboBox { choices = choices }
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(zhangwu.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local n = math.min(tonumber(self.interaction.data or "0") or 0, player:getMark("@tj094__renwang"))
    if n > 0 then
      room:removePlayerMark(player, "@tj094__renwang", n)
      player:drawCards(n, zhangwu.name)
    end
    room:setPlayerMark(player, "@@tj094__zhangwu", 1)
    room:setPlayerMark(player, "@@tj094__zhangwu-turn", 1)
  end,
})

zhangwu:addEffect("invalidity", {
  invalidity_func = function(self, from, skill)
    return from:getMark("@@tj094__zhangwu") > 0 and skill:getSkeleton() and skill:getSkeleton().name == "tj094__rende"
  end,
})

zhangwu:addEffect(fk.AfterDying, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj094__zhangwu") > 0 and not player.dead
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj094__zhangwu", 0)
  end,
})

zhangwu:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card.type == Card.TypeBasic and player:getMark("@@tj094__zhangwu-turn") > 0
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and card.type == Card.TypeBasic and player:getMark("@@tj094__zhangwu-turn") > 0
  end,
})

-- AI：“仁望”≥5 时一次性全部换成牌（之后“仁德”失效，所以留到攒多了再用）
zhangwu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local n = ai.player:getMark("@tj094__renwang")
    if n < 5 then return nil end
    return { {}, {}, tostring(n) }, 10 * n
  end,
})

return zhangwu
