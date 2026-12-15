-- Unit: 虎豹骑 (tj044__hubaoqi) / Skill: 冲锋 (tj044__chongfeng)  -- original
local S = require "packages.tujian.pkg.summon_util"

local chongfeng = fk.CreateSkill {
  name = "tj044__chongfeng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj044__chongfeng"] = "冲锋",
  [":tj044__chongfeng"] = "阵法技，锁定技，与你处于同一队列的角色使用【杀】造成的伤害+1，摸牌阶段摸牌数增加该队列的角色数。你的下家的准备阶段开始时，若其不是与你处于同一队列的角色，你视为对其使用一张【杀】。",
}

chongfeng:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target and player:hasSkill(chongfeng.name) and data.card and data.card.trueName == "slash" and
      S.inFormation(player, target)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

chongfeng:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(chongfeng.name) and S.inFormation(player, target)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.n = data.n + #S.formation(player) + 1
  end,
})

chongfeng:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(chongfeng.name) and target ~= player and target.phase == Player.Start and
      player:getNextAlive() == target and not target.dead and not S.inFormation(player, target) and
      player:canUseTo(Fk:cloneCard("slash"), target, { bypass_distances = true, bypass_times = true })
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:useVirtualCard("slash", nil, player, { target }, chongfeng.name, true)
  end,
})

return chongfeng
