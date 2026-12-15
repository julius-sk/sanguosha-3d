-- General: 军公孙瓒 (tj295__jungongsunzan) / Skill: 白驹 (tj295__baiju)  -- original
local S = require "packages.tujian.pkg.summon_util"

local baiju = fk.CreateSkill {
  name = "tj295__baiju",
}

Fk:loadTranslationTable{
  ["tj295__baiju"] = "白驹",
  [":tj295__baiju"] = "召唤技，游戏开始时，你可以在你的上家和下家分别召唤1个“白马义从”单位，体力4，计入座次和距离计算，无回合且立刻弃置获得的牌，死亡后则不计入座次和距离计算，性别男，势力与你相同，你死亡时其皆死亡。两个“白马义从”单位均拥有“义从”，分别拥有技能“逐虏”和“封胥”。",
  ["#tj295__baiju-invoke"] = "白驹：是否在你的上家和下家各召唤一个“白马义从”？",
}

S.summoners[baiju.name] = function(player)
  local a = S.summon(player, "tj295__baima_zhulu", { before = player, hp = 4, maxHp = 4 })
  local b = S.summon(player, "tj295__baima_fengxu", { after = player, hp = 4, maxHp = 4 })
  if not (a and b) then S.fullLog(player) end
  return a or b
end

baiju:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(baiju.name)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = baiju.name, prompt = "#tj295__baiju-invoke" })
  end,
  on_use = function(self, event, target, player, data)
    S.resummon(player, baiju.name)
  end,
})

-- 白马义从死亡时，公孙瓒获得其「封胥」/「逐虏」
baiju:addEffect(fk.Death, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and (player.general == "tj295__baima_zhulu" or player.general == "tj295__baima_fengxu")
  end,
  on_refresh = function(self, event, target, player, data)
    local owner = S.ownerOf(player)
    if owner and not owner.dead then
      local name = player.general == "tj295__baima_zhulu" and "tj295__zhulu" or "tj295__fengxu"
      player.room:handleAddLoseSkills(owner, name, nil, true, false)
    end
  end,
})

-- AI：召唤两个白马义从（固定位置：上家和下家），总是发动。
baiju:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return baiju
