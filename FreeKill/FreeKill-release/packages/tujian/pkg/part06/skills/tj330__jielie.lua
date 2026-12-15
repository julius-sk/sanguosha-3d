-- General: tj330__tangji (唐姬)  Skill: tj330__jielie (节烈)
-- original
local jielie = fk.CreateSkill{
  name = "tj330__jielie",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj330__jielie"] = "节烈",
  [":tj330__jielie"] = "锁定技，你受到非致命伤害时，你防止此伤害然后失去等量体力。当你的体力值变化后，令“抗歌”角色摸体力变化值张牌；当你或“抗歌”角色死亡后，杀死你或其的角色获得“烈”标记（“烈”角色：1.受到你或“抗歌”角色造成的伤害+1；2.每回合只能使用一种颜色的牌；3.造成伤害后随机废除一个装备栏）。",

  ["@@tj330__lie"] = "烈",
}

local function getKanggeTarget(player)
  local id = player:getMark("tj330__kangge")
  if id == 0 then return nil end
  return player.room:getPlayerById(id)
end

jielie:addEffect(fk.DamageInflicted, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jielie.name) and
      data.damage < player.hp + player.shield
  end,
  on_use = function(self, event, target, player, data)
    local n = data.damage
    data:preventDamage()
    player.room:loseHp(player, n, jielie.name)
  end,
})

jielie:addEffect(fk.HpChanged, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(jielie.name) and data.num ~= 0 then
      local to = getKanggeTarget(player)
      return to and not to.dead
    end
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { getKanggeTarget(player) } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local to = getKanggeTarget(player)
    if to and not to.dead then
      to:drawCards(math.abs(data.num), jielie.name)
    end
  end,
})

jielie:addEffect(fk.Death, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(jielie.name, false, true) then return false end
    if not (data.killer and not data.killer.dead) then return false end
    local to = getKanggeTarget(player)
    return target == player or (to ~= nil and target == to)
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.killer } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local killer = data.killer
    room:setPlayerMark(killer, "@@tj330__lie", 1)
    room:addTableMarkIfNeed(killer, "tj330__lie_src", player.id)
    local to = getKanggeTarget(player)
    if to then
      room:addTableMarkIfNeed(killer, "tj330__lie_src", to.id)
    end
  end,
})

-- effects of the "烈" mark (they stay even after the skill owner dies)
jielie:addEffect(fk.DamageInflicted, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj330__lie") > 0 and data.from and
      table.contains(player:getTableMark("tj330__lie_src"), data.from.id)
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

jielie:addEffect(fk.Damage, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and player:getMark("@@tj330__lie") > 0 and
      #player:getAvailableEquipSlots() > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local slots = player:getAvailableEquipSlots()
    if #slots > 0 then
      room:abortPlayerArea(player, { room:tableRandomPick(slots) })
    end
  end,
})

jielie:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj330__lie") > 0 and
      player:getMark("tj330__lie_color-turn") == 0 and data.card.color ~= Card.NoColor
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "tj330__lie_color-turn", data.card.color)
  end,
})

jielie:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    local color = player:getMark("tj330__lie_color-turn")
    return player:getMark("@@tj330__lie") > 0 and color ~= 0 and card and
      card.color ~= Card.NoColor and card.color ~= color
  end,
})

return jielie
