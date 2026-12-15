
local fenwu = fk.CreateSkill {
  name = "mobile__fenwu",
}

Fk:loadTranslationTable{
  ["mobile__fenwu"] = "奋武",
  [":mobile__fenwu"] = "结束阶段，你可以选择一名其他角色，各视为对对方使用无距离限制的普通【杀】，"..
  "然后你弃置未受到此【杀】伤害的目标角色的一张牌，若为你，你执行一个额外的摸牌和出牌阶段。",

  ["#mobile__fenwu-choose"] = "奋武：你可以选择一名角色，视为与其互相使用【杀】，然后执行效果",
  ["#mobile__fenwu-discard"] = "奋武：弃置 %dest 一张牌",

  ["$mobile__fenwu1"] = "",
  ["$mobile__fenwu2"] = "",
}

fenwu:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fenwu.name) and player.phase == Player.Finish and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#mobile__fenwu-choose",
      skill_name = fenwu.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local use1 = room:useVirtualCard("slash", nil, player, to, fenwu.name, true)
    if player.dead or to.dead then return end
    local use2 = room:useVirtualCard("slash", nil, to, player, fenwu.name, true)
    if player.dead then return end
    local targets = { player, to }
    if use1 and use1.damageDealt and use1.damageDealt[to] then
      table.removeOne(targets, to)
    end
    if use2 and use2.damageDealt and use2.damageDealt[player] then
      table.removeOne(targets, player)
    end
    if table.contains(targets, player) then
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = fenwu.name,
        prompt = "#mobile__fenwu-discard::"..player.id,
        cancelable = false,
      })
      if player.dead then return end
      player:gainAnExtraPhase(Player.Play, fenwu.name, true)
      player:gainAnExtraPhase(Player.Draw, fenwu.name, true)
    end
    if table.contains(targets, to) and not to:isNude() then
      local id = room:askToChooseCard(player, {
        target = to,
        flag = "he",
        skill_name = fenwu.name,
        prompt = "#mobile__fenwu-discard::"..to.id,
      })
      room:throwCard(id, fenwu.name, to, player)
    end
  end,
})

fenwu:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target and player:getMark(fenwu.name) == target.id and player.maxHp > target.maxHp
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, {tos = {target}})
    return true
  end,
  on_use = function(self, event, target, player, data)
    player.room:changeMaxHp(player, -1)
    data:changeDamage(1)
  end
})

return fenwu
