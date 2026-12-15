-- General: 界张飞 (tj100__jiezhangfei)
-- Skill: 咆哮 (tj100__paoxiao)
-- adapted from standard_ex/pkg/general/skills/paoxiao.lua and mobile/pkg/mobile_mougong/skills/paoxiao.lua

local paoxiao = fk.CreateSkill{
  name = "tj100__paoxiao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj100__paoxiao"] = "咆哮",
  [":tj100__paoxiao"] = "锁定技，你使用【杀】无次数限制和无距离限制，本回合第二张【杀】起伤害+1；第三张【杀】起无视防具且不可响应。",
}

paoxiao:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return player:hasSkill(paoxiao.name) and card and card.trueName == "slash"
  end,
  bypass_distances = function(self, player, skill, card)
    return player:hasSkill(paoxiao.name) and card and card.trueName == "slash"
  end,
})

paoxiao:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(paoxiao.name) and data.card.trueName == "slash" then
      -- count the slashes this player has used this turn (the current one included)
      local n = #player.room.logic:getEventsOfScope(GameEvent.UseCard, 3, function(e)
        return e.data.from == player and e.data.card.trueName == "slash"
      end, Player.HistoryTurn)
      if n >= 2 then
        event:setCostData(self, { extra_data = n })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local n = event:getCostData(self).extra_data
    data.additionalDamage = (data.additionalDamage or 0) + 1
    if n >= 3 then
      data.disresponsiveList = table.simpleClone(player.room.players)
      data.extra_data = data.extra_data or {}
      data.extra_data.tj100__paoxiao_armor = true
    end
  end,
})

-- third slash onwards ignores armor (same mechanism as Qinggang Sword)
paoxiao:addEffect(fk.TargetSpecified, {
  can_refresh = function(self, event, target, player, data)
    -- 指定目标（TargetSpecified）发生在 CardUsing 之前，所以这里自己数本回合第几张【杀】
    return target == player and player:hasSkill(paoxiao.name) and data.card.trueName == "slash" and not data.to.dead and
      #player.room.logic:getEventsOfScope(GameEvent.UseCard, 3, function(e)
        return e.data.from == player and e.data.card.trueName == "slash"
      end, Player.HistoryTurn) >= 3
  end,
  on_refresh = function(self, event, target, player, data)
    data.to:addQinggangTag(data)
  end,
})

return paoxiao
