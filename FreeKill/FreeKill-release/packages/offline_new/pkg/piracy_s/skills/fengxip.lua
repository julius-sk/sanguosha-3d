
local fengxip = fk.CreateSkill {
  name = "ofl__fengxip",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__fengxip"] = "凤息",
  [":ofl__fengxip"] = "锁定技，每轮限一次，当你进入濒死状态时，将体力值和手牌数调整至等同于场上横置人数。",
}

fengxip:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fengxip.name) and
      player:usedSkillTimes(fengxip.name, Player.HistoryRound) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = #table.filter(room:getAlivePlayers(false), function (p)
      return p.chained
    end)
    if n ~= player.hp then
      room:changeHp(player, n - player.hp, nil, fengxip.name)
      if player.dead then return end
    end
    if player:getHandcardNum() ~= n then
      n = player:getHandcardNum() - n
      if n > 0 then
        room:askToDiscard(player, {
          min_num = n,
          max_num = n,
          include_equip = false,
          skill_name = fengxip.name,
          cancelable = false,
        })
      else
        player:drawCards(-n, fengxip.name)
      end
    end
  end,
})

return fengxip
