
local zhangmu = fk.CreateSkill {
  name = "zhangmu",
  tags = { Skill.Lord, Skill.Compulsory },
}

Fk:loadTranslationTable{
   ["zhangmu"] = "障目",
   [":zhangmu"] = "昏君技，锁定技，非义军死亡时，其身份不亮出，然后其他角色观看其身份；你杀死任意角色的奖惩均改为摸两张牌。",
}

zhangmu:addEffect(fk.BeforeGameOverJudge, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhangmu.name) and
      target.role ~= "rebel"
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.hideRole = true
    for _, p in ipairs(room.alive_players) do
      if not p:hasSkill(zhangmu.name) then
        room:addTableMark(p, zhangmu.name, target.id)
      end
    end
  end,
})

zhangmu:addEffect(fk.BuryVictim, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhangmu.name) and
      data.killer == player and not (data.extra_data or {}).skip_reward_punish
  end,
  on_use = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.skip_reward_punish = true
    player:drawCards(2, zhangmu.name)
  end,
})

zhangmu:addEffect("visibility", {
  role_visible = function (self, player, target)
    if table.contains(player:getTableMark(zhangmu.name), target.id) then
      return true
    end
  end,
})

return zhangmu
