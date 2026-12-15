local jieshen = fk.CreateSkill {
  name = "jieshen",
}

Fk:loadTranslationTable{
  ["jieshen"] = "节身",
  [":jieshen"] = "回合开始时，你可以执行一个额外的弃牌阶段。若如此做，你摸两张牌并选择一名角色，令其跳过下个弃牌阶段。",

  ["#jieshen-invoke"] = "节身：你可以执行一个弃牌阶段，然后摸两张牌并令一名角色跳过下个弃牌阶段",
  ["#jieshen-choose"] = "节身：令一名角色跳过下个弃牌阶段",
  ["@@jieshen"] = "跳过弃牌阶段",

  ["$jieshen1"] = "时俗贿赂公行，涛岂可独异于世。",
  ["$jieshen2"] = "受礼悬梁，以此为戒。",
}

jieshen:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jieshen.name)
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jieshen.name,
      prompt = "#jieshen-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:gainAnExtraPhase(Player.Discard, jieshen.name, false)
    if player.dead then return end
    player:drawCards(2, jieshen.name)
    if player.dead then return end
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#jieshen-choose",
      skill_name = jieshen.name,
      cancelable = false,
    })[1]
    room:setPlayerMark(to, "@@jieshen", 1)
  end,
})

jieshen:addEffect(fk.EventPhaseChanging, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.phase == Player.Discard and
      not data.skipped and player:getMark("@@jieshen") > 0
  end,
  on_trigger = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@jieshen", 0)
    data.skipped = true
  end,
})

return jieshen