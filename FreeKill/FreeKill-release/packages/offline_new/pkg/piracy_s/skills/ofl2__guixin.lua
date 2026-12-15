
local guixin = fk.CreateSkill {
  name = "ofl2__guixin",
}

Fk:loadTranslationTable{
  ["ofl2__guixin"] = "归心",
  [":ofl2__guixin"] = "你的体力值变化后，你可以获得每名其他角色区域里的一张牌，然后你翻面。",
}

guixin:addEffect(fk.HpChanged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(guixin.name) and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not p:isAllNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = guixin.name,
    }) then
      event:setCostData(self, { tos = room:getOtherPlayers(player) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p:isAllNude() then
        local id = room:askToChooseCard(player, {
          target = p,
          flag = "hej",
          skill_name = guixin.name,
        })
        room:obtainCard(player, id, false, fk.ReasonPrey, player, guixin.name)
        if player.dead then return end
      end
    end
    player:turnOver()
  end,
})

return guixin
