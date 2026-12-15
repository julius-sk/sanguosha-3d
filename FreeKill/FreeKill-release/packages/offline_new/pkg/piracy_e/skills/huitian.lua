
local huitian = fk.CreateSkill{
  name = "ofl__huitian",
}

Fk:loadTranslationTable{
  ["ofl__huitian"] = "回天",
  [":ofl__huitian"] = "每轮限一次，结束阶段，若你本回合使用【杀】造成过伤害且体力不大于2，你可以于本回合结束后执行一个额外回合，"..
  "该回合摸牌阶段你多摸两张牌、使用【杀】无次数限制且伤害+1。每轮开始时，若你发动过两次〖回天〗，你死亡。",

  ["#ofl__huitian-invoke"] = "回天：你可以于回合结束后执行一个额外回合，多摸两张牌、使用【杀】无次数限制且伤害+1！",

  ["$ofl__huitian1"] = "但行此志，九死无悔！",
  ["$ofl__huitian2"] = "还都河洛志未竟，泽济万民愿成空……",
  ["$ofl__huitian3"] = "我志仍存，当以此身逆九天！",
  ["$ofl__huitian4"] = "我心犹怜，纵是天命亦可违！",
}

huitian:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huitian.name) and player.phase == Player.Finish and
      player:usedSkillTimes(huitian.name, Player.HistoryRound) == 0 and player.hp <= 2 and
      #player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == player and e.data.card and e.data.card.trueName == "slash"
      end, Player.HistoryTurn) > 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = huitian.name,
      prompt = "#ofl__huitian-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:gainAnExtraTurn(true, huitian.name)
  end,
})

huitian:addEffect(fk.DrawNCards, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getCurrentExtraTurnReason() == huitian.name
  end,
  on_refresh = function (self, event, target, player, data)
    data.n = data.n + 2
  end,
})

huitian:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return player:getCurrentExtraTurnReason() == huitian.name and card and card.trueName == "slash"
  end,
})

huitian:addEffect(fk.CardUsing, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getCurrentExtraTurnReason() == huitian.name and
      data.card.trueName == "slash"
  end,
  on_refresh = function (self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + 1
  end,
})

huitian:addEffect(fk.RoundStart, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return player:usedSkillTimes(huitian.name, Player.HistoryGame) > 1 and not player.dead
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:killPlayer({ who = player })
  end,
})

return huitian
