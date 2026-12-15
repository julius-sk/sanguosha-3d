local susheng = fk.CreateSkill {
  name = "mhsj__susheng",
}

Fk:loadTranslationTable{
  ["mhsj__susheng"] = "苏生",
  [":mhsj__susheng"] = "当闪耀战姬进入濒死状态时，你可以消耗任意点魔力，令其回复等量点体力和魔力，然后你摸等量张牌。",

  ["#mhsj__susheng-invoke"] = "苏生：消耗任意点魔力，令 %dest 回复等量体力和魔力，你摸等量张牌",
}

local U = require "packages.offline_new.ofl_util"

susheng:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(susheng.name) and
      (target.general:startsWith("mhsj2__") or target.deputyGeneral:startsWith("mhsj2__")) and
      player:getMark("@!mhsj_energy") > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local n = room:askToNumber(player, {
      skill_name = susheng.name,
      prompt = "#mhsj__susheng-invoke::"..target.id,
      min = 1,
      max = player:getMark("@!mhsj_energy"),
      cancelable = true,
    })
    if n then
      event:setCostData(self, { tos = {target}, choice = n })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).choice
    U.costEnergy(player, n, "mhsj")
    if not target.dead then
      room:recover{
        who = target,
        num = n,
        recoverBy = player,
        skillName = susheng.name,
      }
      if target:getMark("@!mhsj_energy") < 5 then
        room:addPlayerMark(target, "@!mhsj_energy", math.min(n, 5 - target:getMark("@!mhsj_energy")))
      end
    end
    if not player.dead then
      player:drawCards(n, susheng.name)
    end
  end,
})

return susheng
