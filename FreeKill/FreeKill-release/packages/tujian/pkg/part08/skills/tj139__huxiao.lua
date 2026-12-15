-- General: 关银屏 (tj139__guanyinping)
-- Skill: 虎啸 (tj139__huxiao)
-- original (extra target part follows tenyear/pkg/tenyear_huicui/skills/guowu.lua)

local huxiao = fk.CreateSkill{
  name = "tj139__huxiao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj139__huxiao"] = "虎啸",
  [":tj139__huxiao"] = "锁定技，当你每回合首次造成火焰伤害后，本回合内：受到该火焰伤害的角色成为你使用牌的目标时，你摸一张牌；你使用即时牌时可额外指定其为目标。",

  ["@@tj139__huxiao-turn"] = "虎啸",
  ["#tj139__huxiao-choose"] = "虎啸：你可以为%arg额外指定“虎啸”角色为目标",
}

huxiao:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(huxiao.name) and data.damageType == fk.FireDamage and
      player:getMark("tj139__huxiao_used-turn") == 0 then
      -- must be the first fire damage dealt by the player this turn
      local first = player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == player and e.data.damageType == fk.FireDamage
      end, Player.HistoryTurn)
      return #first > 0 and first[1].data == data
    end
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj139__huxiao_used-turn", 1)
    if not data.to.dead then
      room:addTableMarkIfNeed(data.to, "@@tj139__huxiao-turn", player.id)
    end
  end,
})

huxiao:addEffect(fk.TargetSpecifying, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and
      table.contains(data.to:getTableMark("@@tj139__huxiao-turn"), player.id)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, huxiao.name)
  end,
})

huxiao:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and not player.dead and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) then
      return table.find(data:getExtraTargets(), function(p)
        return table.contains(p:getTableMark("@@tj139__huxiao-turn"), player.id)
      end) ~= nil
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(data:getExtraTargets(), function(p)
      return table.contains(p:getTableMark("@@tj139__huxiao-turn"), player.id)
    end)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = #targets,
      targets = targets,
      skill_name = huxiao.name,
      prompt = "#tj139__huxiao-choose:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(event:getCostData(self).tos) do
      data:addTarget(p)
    end
  end,
})

return huxiao
