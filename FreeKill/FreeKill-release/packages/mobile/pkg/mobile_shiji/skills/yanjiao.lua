
local yanjiao = fk.CreateSkill {
  name = "mobile__yanjiao",
}

Fk:loadTranslationTable{
  ["mobile__yanjiao"] = "严教",
  [":mobile__yanjiao"] = "出牌阶段限一次，你可以将手牌中一种花色的所有牌交给一名其他角色，你摸等量牌并对其造成1点伤害，"..
  "然后直到你下个出牌阶段开始前，该角色体力值变化后，你摸一张牌。",

  ["#mobile__yanjiao"] = "严教：将手牌中一种花色的牌交给一名角色，你摸等量牌并对其造成1点伤害",
  ["@@mobile__yanjiao"] = "严教",

  ["$mobile__yanjiao1"] = "此篇未记，会儿便不可嬉戏。",
  ["$mobile__yanjiao2"] = "母亲虽严，却皆为汝好。",
}

yanjiao:addEffect("active", {
  anim_type = "offensive",
  prompt = "#mobile__yanjiao",
  interaction = function(self, player)
    local all_choices = { "log_spade", "log_heart", "log_club", "log_diamond" }
    local choices = table.filter(all_choices, function (s)
      return table.find(player:getCardIds("h"), function (id)
        return Fk:getCardById(id):getSuitString(true) == s
      end) ~= nil
    end)
    return UI.OptionBox { options = choices, all_options = all_choices, direct_send = true }
  end,
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(yanjiao.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):getSuitString(true) == self.interaction.data
    end)
    room:moveCardTo(cards, Player.Hand, target, fk.ReasonGive, yanjiao.name, nil, false, player)
    if player.dead then return end
    player:drawCards(#cards, yanjiao.name)
    if target.dead then return end
    room:damage{
      from = player,
      to = target,
      damage = 1,
      skillName = yanjiao.name,
    }
    if player.dead or target.dead then return end
    room:addTableMarkIfNeed(target, "@@mobile__yanjiao", player)
  end,
})

yanjiao:addEffect(fk.HpChanged, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(yanjiao.name) and
      table.contains(target:getTableMark("@@mobile__yanjiao"), player)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, yanjiao.name)
  end,
})

yanjiao:addEffect(fk.EventPhaseStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player, false)) do
      room:removeTableMark(p, "@@mobile__yanjiao", player)
    end
  end,
})

yanjiao:addLoseEffect(function (self, player, is_death)
  local room = player.room
  for _, p in ipairs(room:getOtherPlayers(player, false)) do
    room:removeTableMark(p, "@@mobile__yanjiao", player)
  end
end)

return yanjiao
