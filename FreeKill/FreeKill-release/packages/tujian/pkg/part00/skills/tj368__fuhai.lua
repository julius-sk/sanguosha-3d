-- General: 神孙策 (tj368__shensunce)
-- Skill: 覆海 (tj368__fuhai)
-- adapted from mobile/pkg/mobile_shiji/skills/fuhai.lua (GPL-3.0)
local tj368__fuhai = fk.CreateSkill {
  name = "tj368__fuhai",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj368__fuhai"] = "覆海",
  [":tj368__fuhai"] = "锁定技，有“平定”标记的角色不能响应你对其使用的牌，每回合每名角色限两次，当你使用牌指定这些角色为目标时，你摸一张牌，这些角色死亡时，你增加X点体力上限并摸X张牌（X为其拥有的“平定”标记数）。",
}

tj368__fuhai:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj368__fuhai.name) and data.to:getMark("@tj368__yingba_pingding") > 0
  end,
  on_use = function(self, event, target, player, data)
    data:setDisresponsive(data.to)
    if data.to:getMark("tj368__fuhai_draw-turn") < 2 then
      player.room:addPlayerMark(data.to, "tj368__fuhai_draw-turn", 1)
      player:drawCards(1, tj368__fuhai.name)
    end
  end,
})
tj368__fuhai:addEffect(fk.Death, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj368__fuhai.name) and target:getMark("@tj368__yingba_pingding") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = target:getMark("@tj368__yingba_pingding")
    room:changeMaxHp(player, n)
    if not player.dead then
      player:drawCards(n, tj368__fuhai.name)
    end
  end,
})

return tj368__fuhai
