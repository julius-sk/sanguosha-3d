local guixin = fk.CreateSkill {
  name = "mini__guixin",
}

Fk:loadTranslationTable{
  ["mini__guixin"] = "归心",
  [":mini__guixin"] = "当你受到1点伤害后，你可以获得每名其他角色区域里的一张牌，然后若你以此法获得的牌数大于3，你翻面。",

  ["$mini__guixin1"] = "挟天子以令诸侯，握敕令以制四方！",
  ["$mini__guixin2"] = "天下人才，皆入我麾下！",
}

guixin:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(guixin.name) and
      table.find(player.room.alive_players, function (p)
        return p ~= player and not p:isAllNude()
      end)
  end,
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = guixin.name,
    }) then
      event:setCostData(self, {tos = room:getOtherPlayers(player)})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead and not p:isAllNude() then
        n = n + 1
        local id = room:askToChooseCard(player, {
          target = p,
          flag = "hej",
          skill_name = guixin.name,
        })
        room:obtainCard(player, id, false, fk.ReasonPrey, player, guixin.name)
        if player.dead then return end
      end
    end
    if n > 3 then
      player:turnOver()
    end
  end,
})

return guixin
