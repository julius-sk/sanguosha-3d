-- General: 张温 (tj377__zhangwen) / Skill: 思辨 (tj377__sibian)
-- original（图鉴牌面与十周年「思辨」不同）
-- 取舍：
--   * 「计算至你距离为1的其他角色」= 该角色到你的距离为 1（在其使用牌时判断）。
--   * 「首次脱离其攻击范围」按每名角色每回合各算一次：距离 +1 之前你在其攻击范围内、之后不在，才算脱离。
local sibian = fk.CreateSkill {
  name = "tj377__sibian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj377__sibian"] = "思辨",
  [":tj377__sibian"] = "锁定技，你不能响应计算至你距离为1的其他角色使用的牌。其他角色使用目标包括你的牌结算完毕后，本回合其计算与你距离+1，当你本回合因此首次脱离其攻击范围后，你回复1点体力并摸2张牌。",

  ["@tj377__sibian-turn"] = "思辨 距离+",
}

-- 角色标记（记在使用牌的角色身上）：{ [思辨拥有者 id 的字符串] = 距离加值 }，回合结束清除
local DIST = "tj377__sibian_dist-turn"
local OUT = "tj377__sibian_out-turn" -- 同上，记本回合已因此脱离过的拥有者 id 列表

sibian:addEffect(fk.CardUsing, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(sibian.name) and target:distanceTo(player) == 1
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.disresponsiveList = data.disresponsiveList or {}
    table.insertIfNeed(data.disresponsiveList, player)
  end,
})

sibian:addEffect(fk.CardUseFinished, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(sibian.name) and not target.dead and
      table.contains(data.tos, player)
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local before = target:inMyAttackRange(player)
    local mark = target:getTableMark(DIST)
    local key = tostring(player.id)
    local found = false
    for _, v in ipairs(mark) do
      if v[1] == key then v[2] = v[2] + 1 found = true end
    end
    if not found then table.insert(mark, { key, 1 }) end
    room:setPlayerMark(target, DIST, mark)
    room:addPlayerMark(target, "@tj377__sibian-turn", 1)
    if before and not target:inMyAttackRange(player) and
      not table.contains(target:getTableMark(OUT), player.id) then
      room:addTableMark(target, OUT, player.id)
      if player:isWounded() then
        room:recover{ who = player, num = 1, recoverBy = player, skillName = sibian.name }
      end
      if not player.dead then
        player:drawCards(2, sibian.name)
      end
    end
  end,
})

sibian:addEffect("distance", {
  correct_func = function(self, from, to)
    if to:hasSkill(sibian.name) then
      local key = tostring(to.id)
      for _, v in ipairs(from:getTableMark(DIST)) do
        if v[1] == key then return v[2] end
      end
    end
    return 0
  end,
})

return sibian
