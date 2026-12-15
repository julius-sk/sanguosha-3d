
local fengmo = fk.CreateSkill{
  name = "mini__fengmo",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["mini__fengmo"] = "封魔",
  [":mini__fengmo"] = "限定技，出牌阶段，你可以令其他角色本回合不能使用<font color='red'>♥</font>牌，"..
  "然后若你本回合造成过火焰伤害，你本回合造成的伤害+1。",

  ["#mini__fengmo"] = "封魔：令其他角色本回合不能使用<font color='red'>♥</font>牌！",
  ["@@mini__fengmo-turn"] = "封魔",

  ["$mini__fengmo1"] = "小看铠甲的力量，只会自取灭亡。",
  ["$mini__fengmo2"] = "斩邪除怪，熔于烈焰，消于晨曦。",
}

fengmo:addEffect("active", {
  anim_type = "offensive",
  max_game_use_time = 1,
  card_num = 0,
  target_num = 0,
  prompt = "#mini__fengmo",
  card_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:usedSkillTimes(fengmo.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, player, data)
    return { tos = player.room:getOtherPlayers(player) }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:setPlayerMark(player, "@@mini__fengmo-turn", 1)
    if #room.logic:getActualDamageEvents(1, function (e)
      return e.data.from == player and e.data.damageType == fk.FireDamage
    end, Player.HistoryTurn) > 0 then
      room:addPlayerMark(player, "mini__fengmo_damage-turn", 1)
    end
  end,
})

fengmo:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("mini__fengmo_damage-turn") > 0
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(player:getMark("mini__fengmo_damage-turn"))
  end,
})

fengmo:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    return card and card:matchPattern(".|.|heart") and
      table.find(Fk:currentRoom().alive_players, function (p)
        return p ~= player and p:getMark("@@mini__fengmo-turn") > 0
      end)
  end,
})

return fengmo
