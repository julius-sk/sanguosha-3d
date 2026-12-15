
local zhennu = fk.CreateSkill {
  name = "zhennu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["zhennu"] = "震怒",
  [":zhennu"] = "锁定技，当你的体力值首次降至8点及以下时，在当前阶段结束后，你立即执行一个额外回合并摸四张牌。",
}

local spec = {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhennu.name) and
      player.hp <= 8 and player:usedSkillTimes(zhennu.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room.logic:getCurrentEvent():findParent(GameEvent.Phase):addCleaner(function()
      player:gainAnExtraTurn(false, zhennu.name)
    end)
  end,
}
zhennu:addEffect(fk.HpChanged, spec)
zhennu:addEffect(fk.MaxHpChanged, spec)

zhennu:addEffect(fk.TurnStart, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getCurrentExtraTurnReason() == zhennu.name and
      not player.dead
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(4, zhennu.name)
  end,
})

return zhennu
