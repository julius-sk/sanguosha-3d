
local libing = fk.CreateSkill{
  name = "libing",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["libing"] = "厉兵",
  [":libing"] = "锁定技，你使用非伤害牌结算后，执行上次执行项的下一项（首尾相连）："..
  "1.攻击范围+1；2.摸X张牌（X为执行此项次数+1）；3.使用下一张伤害牌造成的伤害+1。"..
  "你使用伤害牌结算后，重置此技能。",

  ["@libing_damage"] = "造成伤害+",

  ["$libing1"] = "",
  ["$libing2"] = "",
}

libing:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(libing.name) and
      data.card.damage_type == nil
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local index = player:usedSkillTimes(libing.name, Player.HistoryGame) % 3
    if index == 1 then
      room:addPlayerMark(player, "libing_range", 1)
    elseif index == 2 then
      player:addSkillBranchUseHistory(libing.name, "draw", 1)
      player:drawCards(player:usedSkillTimes(libing.name, Player.HistoryGame, "draw"), libing.name)
    elseif index == 0 then
      room:addPlayerMark(player, "@libing_damage", 1)
    end
  end,

  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(libing.name) and
      data.card.damage_type ~= nil
  end,
  on_refresh = function (self, event, target, player, data)
    player:clearSkillHistory(libing.name)
  end,
})

libing:addEffect(fk.CardUsing, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card.damage_type ~= nil and
      player:getMark("@libing_damage") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + player:getMark("@libing_damage")
    player.room:setPlayerMark(player, "@libing_damage", 0)
  end,
})

libing:addEffect("atkrange", {
  correct_func = function (self, from, to)
    return from:getMark("libing_range")
  end,
})

return libing
