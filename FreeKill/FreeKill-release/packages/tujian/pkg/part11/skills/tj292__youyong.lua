-- Unit: 飞熊军 (tj292__feixiongjun) / Skill: 游勇 (tj292__youyong)  -- original
-- 「游击」＝隐座次（用户 2026-12-11 设定）；游击中在引擎里按死亡处理但保留所有参数，解除时在隐藏位置重新召唤
-- （用户 2026-12-13 裁定）。实现见 tj292__feixiong.lua 的 S.setYouji / S.shiftHidden。
local S = require "packages.tujian.pkg.summon_util"

local youyong = fk.CreateSkill {
  name = "tj292__youyong",
}

Fk:loadTranslationTable{
  ["tj292__youyong"] = "游勇",
  [":tj292__youyong"] = "每回合结束时，你进入“游击”状态。每回合开始时，你可与上家或下家交换座次（“游击”时亦可且座次不可见）。（进入“游击”后，自己在所有其他角色眼中处于“调离”）",
  ["@@tj292__youji"] = "游击",
  ["#tj292__youyong-shift"] = "游勇：你可以令 %src 与其上家或下家交换座次",
}

youyong:addEffect(fk.TurnEnd, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(youyong.name) and player:getMark(S.YOUJI) == 0 and S.ownerOf(player) ~= nil
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    S.setYouji(player, true)
  end,
})

youyong:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return S.unitActive(player, youyong.name) and S.ownerOf(player) ~= nil
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local owner = S.ownerOf(player)
    if player:getMark(S.YOUJI) == 0 then
      S.askShift(owner, player, youyong.name)
    else
      -- 游击中：只移动隐藏位置，其他角色看不到
      local choice = owner.room:askToChoice(owner, {
        choices = { "tj_summon_shift_last", "tj_summon_shift_next", "Cancel" },
        skill_name = youyong.name,
        prompt = "#tj_summon-shift:" .. player.id,
      })
      if choice ~= "Cancel" then
        S.shiftHidden(player, choice == "tj_summon_shift_next" and 1 or -1)
      end
    end
  end,
})

-- 游击中不能成为其他角色使用牌的目标（引擎里已算死亡，这里再明确禁止一次）
youyong:addEffect("prohibit", {
  global = true,
  is_prohibited = function(self, from, to, card)
    return to and to:getMark("@@tj292__youji") ~= 0 and from ~= to
  end,
})

return youyong
