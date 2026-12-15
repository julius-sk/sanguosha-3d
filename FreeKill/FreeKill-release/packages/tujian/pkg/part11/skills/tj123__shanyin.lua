-- Unit: 无当飞军 (tj123__wudangfeijun) / Skill: 山隐 (tj123__shanyin)  -- original
local S = require "packages.tujian.pkg.summon_util"

local shanyin = fk.CreateSkill {
  name = "tj123__shanyin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj123__shanyin"] = "山隐",
  [":tj123__shanyin"] = "锁定技，你无法成为单目标牌的目标。每回合限一次，当你与王平座次交换后，你回复一点体力，王平摸一张牌。",
}

-- 用户 2026-12-11 裁定：「单目标」按牌使用时实际指定的目标数算，不按牌面种类。
-- 所以在成为目标时判断：此牌只指定了一个目标（就是你）时，取消之。
shanyin:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shanyin.name) and data.card.type ~= Card.TypeEquip and
      #data.use.tos == 1
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:cancelTarget(player)
  end,
})

shanyin:addEffect(S.UnitSeatChanged, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    local owner = S.ownerOf(player)
    return target == player and player:hasSkill(shanyin.name) and owner and
      table.contains(data.swapped, owner) and player:usedEffectTimes(self.name, Player.HistoryTurn) == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:isWounded() then
      room:recover{ who = player, num = 1, recoverBy = player, skillName = shanyin.name }
    end
    local owner = S.ownerOf(player)
    if owner and not owner.dead then
      owner:drawCards(1, shanyin.name)
    end
  end,
})

return shanyin
