
local chenglue = fk.CreateSkill {
  name = "wzzz__chenglue",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["wzzz__chenglue"] = "成略",
  [":wzzz__chenglue"] = "出牌阶段限一次，你可以摸一张牌，然后弃置一张手牌，"..
  "若如此做，直到回合结束，你使用与弃置牌花色相同的牌无距离次数限制。",

  ["#wzzz__chenglue"] = "成略：摸一张牌，弃置一张手牌，本回合使用此花色牌无距离次数限制",
  ["@wzzz__chenglue-turn"] = "成略",

  ["$wzzz__chenglue1"] = "胸有成竹，谋略连发。",
  ["$wzzz__chenglue2"] = "计谋万千，我皆可成。",
}

chenglue:addEffect("active", {
  anim_type = "switch",
  prompt = "#wzzz__chenglue",
  can_use = function(self, player)
    return player:usedSkillTimes(chenglue.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    player:drawCards(1, chenglue.name)
    if player.dead then return end
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = chenglue.name,
      cancelable = false,
      prompt = "#wzzz__chenglue",
      skip = true,
    })
    if #card == 0 then return end
    local suit = Fk:getCardById(card[1]):getSuitString(true)
    if suit ~= "log_nosuit" then
      room:addTableMarkIfNeed(player, "@wzzz__chenglue-turn", suit)
    end
    room:throwCard(card, chenglue.name, player, player)
  end,
})

chenglue:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("@wzzz__chenglue-turn"), data.card:getSuitString(true))
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

chenglue:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    local mark = player:getTableMark("@wzzz__chenglue-turn")
    if #mark > 0 then
      return card and card:matchVSPattern(".|.|" ..
        table.concat(table.map(mark, function(suit) return string.sub(suit, 5) end), ","))
    end
  end,
  bypass_distances = function(self, player, skill, card)
    local mark = player:getTableMark("@wzzz__chenglue-turn")
    if #mark > 0 then
      return card and card:matchVSPattern(".|.|" ..
        table.concat(table.map(mark, function(suit) return string.sub(suit, 5) end), ","))
    end
  end,
})

return chenglue
