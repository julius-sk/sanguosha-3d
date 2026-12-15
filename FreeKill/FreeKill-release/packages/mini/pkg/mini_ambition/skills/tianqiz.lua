local tianqi = fk.CreateSkill {
  name = "tianqiz",
}

Fk:loadTranslationTable{
  ["tianqiz"] = "天启",
  [":tianqiz"] = "出牌阶段限一次，你可以选择一名有手牌的角色，将其手牌中本回合被使用过的牌名的牌置于其武将牌上，直到其受到伤害后。" ..
  "若其因此放置了“众信”记录牌名的牌或所有手牌，你可令其将手牌摸至体力上限。",

  ["#tianqiz-active"] = "天启：你可令一名有手牌的角色将手牌中本回合被使用过的牌名的牌置于武将牌上，直到其受到伤害",
  ["$tianqiz"] = "天启",
  ["#tianqiz-draw"] = "天启：你可令 %dest 将手牌摸至体力上限",

  ["$tianqiz1"] = "吾得天宣化，志在普救万民。",
  ["$tianqiz2"] = "承天大道，当为生民以开太平之世。",
}

tianqi:addEffect("active", {
  prompt = "#tianqiz-active",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return
      player:usedSkillTimes(tianqi.name, Player.HistoryPhase) == 0 and
      #player:getTableMark("tianqiz_record-turn-noclear") > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    ---@type string
    local skillName = tianqi.name
    local from = effect.from
    local to = effect.tos[1]

    local handcards = to:getCardIds("h")
    local toPut = table.filter(handcards, function(id)
      return table.contains(from:getTableMark("tianqiz_record-turn-noclear"), Fk:getCardById(id).trueName)
    end)

    if #toPut > 0 then
      local sameName = table.find(toPut, function(id)
        return table.contains(from:getTableMark("@$zhongxin_record-noclear"), Fk:getCardById(id).trueName)
      end)
      to:addToPile("$tianqiz", toPut, false, skillName, from)
      if
        from:isAlive() and
        to:isAlive() and
        (#handcards == #toPut or sameName) and
        to.maxHp - #to:getCardIds("h") > 0 and
        room:askToSkillInvoke(from, { skill_name = skillName, prompt = "#tianqiz-draw::" .. to.id })
      then
        to:drawCards(to.maxHp - #to:getCardIds("h"), skillName)
      end
    end
  end,
})

tianqi:addEffect(fk.AfterCardUseDeclared, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(tianqi.name, true, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "tianqiz_record-turn-noclear", data.card.trueName)
  end,
})

tianqi:addEffect(fk.Damaged, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and #player:getPile("$tianqiz") > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, player:getPile("$tianqiz"), false, fk.ReasonPrey, player, tianqi.name)
  end,
})

tianqi:addAcquireEffect(function (self, player, isStart)
  if not isStart then
    local cardNames = player:getTableMark("tianqiz_record-turn-noclear")
    local room = player.room
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      table.insertIfNeed(cardNames, e.data.card.trueName)
    end, Player.HistoryTurn)

    room:setPlayerMark(player, "tianqiz_record-turn-noclear", cardNames)
  end
end)

return tianqi
