local kuangfeng = fk.CreateSkill {
  name = "ofl__kuangfeng",
}

Fk:loadTranslationTable{
  ["ofl__kuangfeng"] = "狂风",
  [":ofl__kuangfeng"] = "回合结束时，你可以移去任意张“星”并选择等量名角色，若如此做，直到你下个回合开始前，这些角色受到火焰伤害时，"..
  "此伤害+1。若如此做，你可以令所有角色依次视为使用一张无距离限制的火【杀】。",

  ["#ofl__kuangfeng-invoke"] = "狂风：移去任意张“星”并选择等量名角色，其受到火焰伤害+1，然后可以令所有角色视为使用火【杀】",
  ["#ofl__kuangfeng-slash"] = "狂风：是否令所有角色依次视为使用一张无距离限制的火【杀】？",
  ["#ofl__kuangfeng-use"] = "狂风：请视为使用一张无距离限制的火【杀】",

  ["$ofl__kuangfeng1"] = "风——起！",
  ["$ofl__kuangfeng2"] = "万事俱备，只欠业火。",
}

kuangfeng:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuangfeng.name) and #player:getPile("$star") > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player,{
      min_num = 1,
      max_num = #player:getPile("$star"),
      min_card_num = 1,
      max_card_num = #player:getPile("$star"),
      targets = room.alive_players,
      skill_name = kuangfeng.name,
      pattern = tostring(Exppattern{ id = player:getPile("$star") }),
      expand_pile = "$star",
      equal = true,
      prompt = "#ofl__kuangfeng-invoke",
    })
    if #tos > 0 and #cards > 0 then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      room:addPlayerMark(p, "@@kuangfeng")
    end
    room:setPlayerMark(player, "_kuangfeng", table.map(event:getCostData(self).tos, Util.IdMapper))
    room:moveCardTo(event:getCostData(self).cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, kuangfeng.name, nil, true, player)
    if player.dead then return end
    if room:askToSkillInvoke(player, {
      skill_name = kuangfeng.name,
      prompt = "#ofl__kuangfeng-slash",
    }) then
      room:doIndicate(player, room.alive_players)
      for _, p in ipairs(room:getAlivePlayers()) do
        if not p.dead then
          room:askToUseVirtualCard(p, {
            name = "fire__slash",
            skill_name = kuangfeng.name,
            prompt = "#ofl__kuangfeng-use",
            cancelable = false,
            extra_data = {
              bypass_distances = true,
              bypass_times = true,
              extraUse = true,
            },
          })
        end
      end
    end
  end,
})

kuangfeng:addEffect(fk.DamageInflicted, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(kuangfeng.name) and target:getMark("@@kuangfeng") > 0 and
      data.damageType == fk.FireDamage and table.contains(player:getTableMark("_kuangfeng"), target.id)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    data:changeDamage(1)
  end,
})

local spec = {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("_kuangfeng") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, id in ipairs(player:getMark("_kuangfeng")) do
      room:removePlayerMark(room:getPlayerById(id), "@@kuangfeng")
    end
    room:setPlayerMark(player, "_kuangfeng", 0)
  end,
}
kuangfeng:addEffect(fk.TurnStart, spec)
kuangfeng:addEffect(fk.Death, spec)

return kuangfeng
