
local mingxi = fk.CreateSkill {
  name = "mingxi",
}

Fk:loadTranslationTable{
  ["mingxi"] = "冥袭",
  [":mingxi"] = "每局游戏限一次，回合结束时，若你已受伤，你可以摸当前体力值张牌并执行一个仅有出牌阶段的额外回合，"..
  "该阶段你使用牌无距离限制，此回合你每击杀一名角色，此技能可使用次数+1。",

  ["#mingxi-invoke"] = "冥袭：你可以摸%arg张牌，执行一个仅有出牌阶段的额外回合！",

  ["$mingxi1"] = "龙胆翻作修罗怒，杀尽尘寰有罪徒！",
  ["$mingxi2"] = "一身恶业难脱负，送尔重入鬼门关！",
}

mingxi:addEffect(fk.TurnEnd, {
  anim_type = "big",
  times = function (self, player)
    return 1 + player:getMark(mingxi.name) - player:usedSkillTimes(mingxi.name, Player.HistoryGame)
  end,
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(mingxi.name) and
      player:isWounded() and
      player:usedSkillTimes(mingxi.name, Player.HistoryGame) < 1 + player:getMark(mingxi.name)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = mingxi.name,
      prompt = "#mingxi-invoke:::" .. player.hp,
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(player.hp, mingxi.name)
    if not player.dead then
      player:gainAnExtraTurn(true, mingxi.name, { Player.Play })
    end
  end,
})

mingxi:addEffect(fk.Deathed, {
  can_refresh = function(self, event, target, player, data)
    return data.killer == player and player:getCurrentExtraTurnReason() == mingxi.name and
      not player.dead
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, mingxi.name)
  end,
})

mingxi:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return player:getCurrentExtraTurnReason() == mingxi.name and card
  end,
})

return mingxi
