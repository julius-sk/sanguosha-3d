local wd__pingman = fk.CreateSkill {
  name = "wd__pingman"
}

Fk:loadTranslationTable{
  ['wd__pingman'] = '平蛮',
  [':wd__pingman'] = '锁定技，其他角色的结束阶段开始时，若于此回合内被该角色选择过为其使用牌的目标的角色数量大于你的体力值，你摸一张牌。',
}

wd__pingman:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  frequency = Skill.Compulsory,
  can_trigger = function(self, event, target, player)
    return player:hasSkill(wd__pingman.name) and target ~= player and target.phase == Player.Finish
      and target:getMark("wd__pingman-turn") ~= 0 and #target:getMark("wd__pingman-turn") > player.hp
  end,
  on_use = function(self, event, target, player)
    player:drawCards(1, wd__pingman.name)
  end,

  can_refresh = function(self, event, target, player)
    return target == player and player.phase ~= Player.NotActive
  end,
  on_refresh = function(self, event, target, player)
    local mark = player:getMark("wd__pingman-turn")
    if mark == 0 then mark = {} end
    for _, id in ipairs(AimGroup:getAllTargets(player.room.currentUse.tos)) do
      table.insertIfNeed(mark, id)
    end
    player.room:setPlayerMark(player, "wd__pingman-turn", mark)
  end,
})

return wd__pingman
