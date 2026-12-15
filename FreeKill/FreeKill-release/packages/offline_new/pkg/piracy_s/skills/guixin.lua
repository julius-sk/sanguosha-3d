local guixin = fk.CreateSkill {
  name = "ofl__guixin",
}

Fk:loadTranslationTable{
  ["ofl__guixin"] = "归心",
  [":ofl__guixin"] = "每轮开始时或当你受到伤害后，你可以获得所有其他角色各一张牌。",
}

local spec = {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return (target == player or event == fk.RoundStart) and player:hasSkill(guixin.name) and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not p:isNude()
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
      if not p.dead and not p:isNude() then
        local id = room:askToChooseCard(player, {
          target = p,
          flag = "he",
          skill_name = guixin.name,
        })
        room:obtainCard(player, id, false, fk.ReasonPrey, player, guixin.name)
        if player.dead then return end
      end
    end
  end,
}
guixin:addEffect(fk.RoundStart, spec)
guixin:addEffect(fk.Damaged, spec)

guixin:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    local player = ai.player
    return ai:getBenefitOfEvents(function(logic)
      for _, p in ipairs(ai.room:getOtherPlayers(player)) do
        local ret, _ = ai:askToChooseCards({
          cards = p:getCardIds("he"),
          skill_name = guixin.name,
          data = {
            toArea = Card.PlayerHand,
            target = ai.player,
            reason = fk.ReasonPrey,
            proposer = ai.player,
          }
        })
        logic:obtainCard(ai.player, ret, false, fk.ReasonPrey, ai.player, guixin.name)
      end
    end) > 0
  end,
})

return guixin
