
local mizui = fk.CreateSkill {
  name = "mizui",
}

Fk:loadTranslationTable{
  ["mizui"] = "迷醉",
  [":mizui"] = "你的红色【杀】或属性【杀】造成伤害后，你可以弃置受伤角色两张牌。",

  ["#mizui-invoke"] = "迷醉：你可以弃置 %dest 两张牌",
}

mizui:addEffect(fk.Damage, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mizui.name) and
      data.card and data.card.trueName == "slash" and
      (data.card.color == Card.Red or data.card.damage_type ~= fk.NormalDamage) and
      not data.to:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = mizui.name,
      prompt = "#mizui-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.to == player then
      room:askToDiscard(player, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = mizui.name,
        cancelable = false,
      })
    else
      local cards = room:askToChooseCards(player, {
        min = 2,
        max = 2,
        skill_name = mizui.name,
        target = data.to,
        flag = "he",
      })
      room:throwCard(cards, mizui.name, data.to, player)
    end
  end,
})

mizui:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    local target = ai.room:getPlayerById(tonumber(string.split(ai.data[2], ":")[3]))
    local player = ai.player
    local ret, benefit = player.ai:askToChooseCards({
      cards = target:getCardIds("he"),
      skill_name = self.skill_name,
      data = {
        min = 2,
        max = 2,
        toArea = Card.DiscardPile,
        reason = fk.ReasonDiscard,
        proposer = player,
      },
    })
    return ai:getBenefitOfEvents(function(logic)
      logic:throwCard(ret, self.skill_name, target, player)
    end) >= 0
  end,
})

return mizui
