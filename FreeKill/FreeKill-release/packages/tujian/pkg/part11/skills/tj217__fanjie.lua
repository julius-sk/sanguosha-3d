-- Unit: 解烦卫 (tj217__jiefanwei) / Skill: 烦解 (tj217__fanjie)  -- original
-- 牌面（2026-12-11 更新）：符合条件的角色在自己的出牌阶段可以发动（附加技能「烦解」），未写次数限制。
local fanjie = fk.CreateSkill {
  name = "tj217__fanjie",
  attached_skill_name = "tj217__fanjie_active&",
}

Fk:loadTranslationTable{
  ["tj217__fanjie"] = "烦解",
  [":tj217__fanjie"] = "与你距离为1的同势力角色的出牌阶段：1.受伤的角色可以令你失去一点体力然后自己回复一点体力并获得一个阴阳鱼，2.手牌数小于体力上限的角色可以令你失去一点体力然后自己获得两个阴阳鱼。",
}

local function refresh(room)
  local has = table.find(room.alive_players, function(p) return p:hasSkill(fanjie.name, true) end) ~= nil
  for _, p in ipairs(room.alive_players) do
    local need = has and not p:hasSkill(fanjie.name, true)
    if need ~= p:hasSkill(fanjie.attached_skill_name, true) then
      room:handleAddLoseSkills(p, (need and "" or "-") .. fanjie.attached_skill_name, nil, false, true)
    end
  end
end

fanjie:addAcquireEffect(function(self, player)
  refresh(player.room)
end)

fanjie:addLoseEffect(function(self, player)
  refresh(player.room)
end)

fanjie:addEffect(fk.Deathed, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(fanjie.name, true, true)
  end,
  on_refresh = function(self, event, target, player, data)
    refresh(player.room)
  end,
})

return fanjie
