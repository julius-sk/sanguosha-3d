-- General: 威吕布 (tj271__weilvbu)
-- Skill: 骁武 (tj271__xiaowu)
-- adapted from tenyear/pkg/tenyear_wei/skills/xiaowu.lua (GPL-3.0)
local xiaowu = fk.CreateSkill {
  name = "tj271__xiaowu",
}

Fk:loadTranslationTable{
  ["tj271__xiaowu"] = "骁武",
  [":tj271__xiaowu"] = "出牌阶段限一次，你可以弃置一张牌并摸一张牌，该牌视为随机一张牌面信息中有“【杀】”的牌（以此法获得的牌使用时不计入次数），然后当你下一次造成伤害后，此技能视为未发动过且本回合摸的牌数改为2。）",

  ["#tj271__xiaowu"] = "骁武：弃一张牌，获得%arg张描述包含【杀】的牌",
  ["@@tj271__xiaowu-inhand"] = "骁武",
}

xiaowu:addEffect("active", {
  anim_type = "drawcard",
  prompt = function (self, player)
    local n = player:getMark("tj271__xiaowu-turn") > 0 and 2 or 1
    return "#tj271__xiaowu:::"..n
  end,
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(xiaowu.name, Player.HistoryPhase) == 0 and
      table.find(Fk:currentRoom().draw_pile, function (id)
        return Fk:getCardById(id).trueName == "slash" or
          string.find(Fk:translate(":"..Fk:getCardById(id).name, "zh_CN"), "【杀】") ~= nil
      end)
  end,
  card_filter = function (self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:throwCard(effect.cards, xiaowu.name, player, player)
    if player.dead then return end
    local cards = table.filter(room.draw_pile, function (id)
      return Fk:getCardById(id).trueName == "slash" or
        string.find(Fk:translate(":" .. Fk:getCardById(id).name, "zh_CN"), "【杀】") ~= nil
    end)
    if #cards > 0 then
      local n = player:getMark("tj271__xiaowu-turn") > 0 and 2 or 1
      room:setPlayerMark(player, "tj271__xiaowu_wait", 1)
      room:moveCardTo(room:tableRandomPick(cards, n), Card.PlayerHand, player, fk.ReasonJustMove, xiaowu.name, nil, false, player,
        "@@tj271__xiaowu-inhand")
    end
  end,
})
xiaowu:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card:getMark("@@tj271__xiaowu-inhand") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.extraUse = true
  end,
})
xiaowu:addEffect(fk.Damage, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(xiaowu.name, true) and player:getMark("tj271__xiaowu_wait") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    -- only the next damage after each use resets the skill
    player.room:setPlayerMark(player, "tj271__xiaowu_wait", 0)
    player:setSkillUseHistory(xiaowu.name, 0, Player.HistoryPhase)
    player.room:setPlayerMark(player, "tj271__xiaowu-turn", 1)
  end,
})
xiaowu:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card:getMark("@@tj271__xiaowu-inhand") > 0
  end,
})

-- AI：弃一张最不值钱的牌（不弃【桃】）换一张带【杀】的牌
xiaowu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    if #cards == 0 then return end
    ai:sortCards(cards, "keep_value")
    return { { cards[1] }, {} }, 20
  end,
})

return xiaowu
