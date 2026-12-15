
local chihu = fk.CreateSkill{
  name = "ofl_qg__chihu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__chihu"] = "赤虎",
  [":ofl_qg__chihu"] = "锁定技，若你的手牌不为全场最多，摸牌阶段你多摸两张牌；若你的体力值不为全场最高，你造成的伤害+1。",
}

chihu:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(chihu.name) and
      table.find(player.room.alive_players, function (p)
        return p:getHandcardNum() > player:getHandcardNum()
      end)
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + 2
  end,
})

chihu:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(chihu.name) and
      table.find(player.room.alive_players, function (p)
        return p.hp > player.hp
      end)
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

return chihu
