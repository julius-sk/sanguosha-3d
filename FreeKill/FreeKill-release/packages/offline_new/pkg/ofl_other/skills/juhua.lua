
local juhua = fk.CreateSkill({
  name = "juhua",
})

Fk:loadTranslationTable{
  ["juhua"] = "巨化",
  [":juhua"] = "出牌阶段限一次，你可以喊出“我是奶龙”并弃置任意张手牌，增加等量体力上限。"..
  "本回合结束时，你选择回复等同于你本回合造成伤害值的体力或摸两张牌。",

  ["#juhua"] = "巨化：喊出“我是奶龙”并弃置任意张手牌，增加等量体力上限，回合结束执行效果",
  ["I'm nailong"] = "我是奶龙！",
  ["juhua_recover"] = "回复%arg点体力",
}

juhua:addEffect("active", {
  anim_type = "special",
  prompt = "#juhua",
  min_card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(juhua.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    player:chat(Fk:translate("I'm nailong"))
    room:throwCard(effect.cards, juhua.name, player, player)
    if player.dead then return end
    room:changeMaxHp(player, #effect.cards)
  end
})

juhua:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and not player.dead and
      player:usedSkillTimes(juhua.name, Player.HistoryTurn) > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local n = 0
    room.logic:getActualDamageEvents(1, function (e)
      if e.data.from == player then
        n = n + e.data.damage
      end
    end, Player.HistoryTurn)
    local choice = room:askToChoice(player, {
      skill_name = juhua.name,
      choices = { "juhua_recover:::"..n, "draw2" },
    })
    if choice == "draw2" then
      player:drawCards(2, juhua.name)
    elseif n > 0 then
      room:recover{
        who = player,
        num = n,
        recoverBy = player,
        skillName = juhua.name,
      }
    end
  end,
})

return juhua
