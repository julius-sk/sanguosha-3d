
local jiaozi = fk.CreateSkill{
  name = "wzzz__jiaozi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__jiaozi"] = "骄恣",
  [":wzzz__jiaozi"] = "锁定技，当你造成伤害时，若你的手牌最多，此伤害+1。",

  ["$wzzz__jiaozi1"] = "今日之获，皆是吾之功劳。",
  ["$wzzz__jiaozi2"] = "今吾于此，尔等皆为飞灰！",
}

jiaozi:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiaozi.name) and
      table.every(player.room.alive_players, function(p)
        return player:getHandcardNum() >= p:getHandcardNum()
      end)
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

return jiaozi
