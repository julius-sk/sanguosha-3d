-- General: tj347__matie (马铁)  Skill: 追击
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhuiji.lua

local zhuiji = fk.CreateSkill {
  name = "tj347__zhuiji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj347__zhuiji"] = "追击",

  [":tj347__zhuiji"] = "锁定技，当你对其他角色使用牌后，你本回合计算与其的距离视为1。",
}

zhuiji:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhuiji.name) and
      table.find(data.tos, function (p)
        return p ~= player and not table.contains(player:getTableMark("tj347__zhuiji-turn"), p.id) and not p.dead
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(data.tos) do
      if p ~= player and not p.dead then
        room:addTableMark(player, "tj347__zhuiji-turn", p.id)
      end
    end
  end,
})

zhuiji:addEffect("distance", {
  fixed_func = function(self, from, to)
    if table.contains(from:getTableMark("tj347__zhuiji-turn"), to.id) then
      return 1
    end
  end,
})

return zhuiji
