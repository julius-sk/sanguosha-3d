
local wuyuan = fk.CreateSkill {
  name = "wzzz__wuyuan",
}

Fk:loadTranslationTable{
  ["wzzz__wuyuan"] = "武缘",
  [":wzzz__wuyuan"] = "出牌阶段限一次，你可以展示并交给一名其他角色一张【杀】，然后你回复1点体力，令该角色摸一张牌。"..
  "若此【杀】为：红色，其额外摸一张牌；黑色，其下回合使用【杀】的次数+1。",

  ["#wzzz__wuyuan"] = "武缘：交给一名其他角色一张【杀】，你回复1点体力，其摸牌",

  ["$wzzz__wuyuan1"] = "今日柿满枝头，不知长生何在。",
  ["$wzzz__wuyuan2"] = "喏，这可是最后一个，吃完便去温书。",
}

wuyuan:addEffect("active", {
  anim_type = "support",
  prompt = "#wzzz__wuyuan",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(wuyuan.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).trueName == "slash"
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local color = Fk:getCardById(effect.cards[1]).color
    player:showCards(effect.cards)
    if target.dead or not table.contains(player:getCardIds("h"), effect.cards[1]) then return end
    room:moveCardTo(effect.cards, Card.PlayerHand, target, fk.ReasonGive, wuyuan.name, nil, true, player)
    if not player.dead then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = wuyuan.name,
      }
    end
    if not target.dead then
      if color == Card.Red then
        target:drawCards(2, wuyuan.name)
      else
        target:drawCards(1, wuyuan.name)
        if color == Card.Black and not target.dead then
          room:addPlayerMark(target, wuyuan.name, 1)
        end
      end
    end
  end,
})

wuyuan:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark(wuyuan.name) > 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, MarkEnum.SlashResidue.."-turn", player:getMark(wuyuan.name))
    room:setPlayerMark(player, wuyuan.name, 0)
  end,
})

return wuyuan
