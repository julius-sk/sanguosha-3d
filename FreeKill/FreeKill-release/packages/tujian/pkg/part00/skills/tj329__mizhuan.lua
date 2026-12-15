-- General: 张道陵 (tj329__zhangdaoling)
-- Skill: 秘篆 (tj329__mizhuan)
-- original
local mizhuan = fk.CreateSkill {
  name = "tj329__mizhuan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj329__mizhuan"] = "秘篆",
  [":tj329__mizhuan"] = "锁定技，游戏开始时你随机获得一个花色标记。你的回合外，不为此花色的牌对你无效，然后你的花色标记变成那张牌的花色。",

  ["@tj329__mizhuan"] = "秘篆",
  ["#tj329__mizhuan_nullify"] = "由于 %arg 的效果，%arg2 对 %from 无效",
}

mizhuan:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(mizhuan.name)
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj329__mizhuan",
      table.random({ "log_spade", "log_heart", "log_club", "log_diamond" }))
  end,
})

mizhuan:addEffect(fk.BeforeCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return data.to == player and player:hasSkill(mizhuan.name) and player.room.current ~= player and
      player:getMark("@tj329__mizhuan") ~= 0 and
      data.card:getSuitString(true) ~= player:getMark("@tj329__mizhuan")
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.nullified = true
    room:sendLog{
      type = "#tj329__mizhuan_nullify",
      from = player.id,
      arg = mizhuan.name,
      arg2 = data.card:toLogString(),
    }
    room:setPlayerMark(player, "@tj329__mizhuan", data.card:getSuitString(true))
  end,
})

mizhuan:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tj329__mizhuan", 0)
end)

return mizhuan
