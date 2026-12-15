
local jigong = fk.CreateSkill {
  name = "wzzz__jigong",
}

Fk:loadTranslationTable{
  ["wzzz__jigong"] = "急攻",
  [":wzzz__jigong"] = "出牌阶段开始时，你可以摸一至两张牌，然后你本回合的手牌上限改为X（X为你此阶段造成过的伤害值），"..
  "弃牌阶段开始时，若X不小于你摸的牌数，你回复1点体力。",

  ["#wzzz__jigong-choice"] = "急攻：摸一至两张牌，本回合手牌上限改为造成伤害值",
  ["@wzzz__jigong-turn"] = "急攻",

  ["$wzzz__jigong1"] = "主公兵多将猛，何须萎缩隐忍？",
  ["$wzzz__jigong2"] = "敌寡我众，此乃天赐良机！",
}


jigong:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jigong.name) and player.phase == Player.Play
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "1", "2" },
      skill_name = jigong.name,
      prompt = "#wzzz__jigong-choice",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = tonumber(choice) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).choice
    room:addPlayerMark(player, "wzzz__jigong_draw-turn", n)
    room:setPlayerMark(player, "@wzzz__jigong-turn",
      string.format("%d/%d", player:getMark("wzzz__jigong_draw-turn"), player:getMark("wzzz__jigong_damage-turn")))
    player:drawCards(n, jigong.name)
  end,
})

jigong:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Discard and
      player:usedSkillTimes(jigong.name, Player.HistoryTurn) > 0 and
      player:getMark("wzzz__jigong_damage-turn") >= player:getMark("wzzz__jigong_draw-turn")
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = jigong.name,
    }
  end,
})

jigong:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:usedSkillTimes(jigong.name, Player.HistoryPhase) > 0 and not player.dead
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "wzzz__jigong_damage-turn", data.damage)
    room:setPlayerMark(player, "@wzzz__jigong-turn",
      string.format("%d/%d", player:getMark("wzzz__jigong_draw-turn"), player:getMark("wzzz__jigong_damage-turn")))
  end,
})

jigong:addEffect("maxcards", {
  fixed_func = function (self, player)
    if player:usedSkillTimes(jigong.name, Player.HistoryTurn) > 0 then
      return player:getMark("wzzz__jigong_damage-turn")
    end
  end,
})

return jigong
