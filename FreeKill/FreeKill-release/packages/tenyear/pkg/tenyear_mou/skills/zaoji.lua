
local zaoji = fk.CreateSkill {
  name = "zaoji",
}

Fk:loadTranslationTable{
  ["zaoji"] = "造疾",
  [":zaoji"] = "当你受到伤害后，你可以摸三张牌，然后弃置其中的【杀】。当你造成伤害时，你可以弃置一张【杀】令此伤害+1。",

  ["#zaoji-discard"] = "造疾：你可以弃置一张【杀】，令你对 %dest 造成的伤害+1",

  ["$zaoji1"] = "",
  ["$zaoji2"] = "",
}

zaoji:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = player:drawCards(3, zaoji.name)
    cards = table.filter(cards, function (id)
      return Fk:getCardById(id).trueName == "slash" and
        table.contains(player:getCardIds("h"), id) and not player:prohibitDiscard(id)
    end)
    if #cards > 0 then
      room:throwCard(cards, zaoji.name, player, player)
    end
  end,
})

zaoji:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zaoji.name) and
      not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = zaoji.name,
      pattern = "slash",
      prompt = "#zaoji-discard::"..data.to.id,
      cancelable = true,
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, { tos = { data.to }, cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
    player.room:throwCard(event:getCostData(self).cards, zaoji.name, player, player)
  end,
})

zaoji:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    return ai:getBenefitOfEvents(function(logic)
      logic:drawCards(ai.player, 3)
    end) >= 0
  end,
})

return zaoji
