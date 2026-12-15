
local manji = fk.CreateSkill {
  name = "ofl_qg__manji",
}

Fk:loadTranslationTable{
  ["ofl_qg__manji"] = "蛮击",
  [":ofl_qg__manji"] = "你使用【杀】指定唯一目标后，你可以弃置其一张牌，若此牌是【杀】，你本次使用的【杀】伤害+1；若此牌不是【杀】，你获得之。",

  ["#ofl_qg__manji-invoke"] = "蛮击：你可以弃置 %dest 一张牌，若为【杀】则伤害+1，否则你获得之",
}

manji:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(manji.name) and
      data.card.trueName == "slash" and data:isOnlyTarget(data.to) and
      not data.to:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = manji.name,
      prompt = "#ofl_qg__manji-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = room:askToChooseCard(player, {
      target = data.to,
      flag = "he",
      skill_name = manji.name,
    })
    local card = Fk:getCardById(id)
    room:throwCard(id, manji.name, data.to, player)
    if card.trueName == "slash" then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    elseif table.contains(room.discard_pile, id) and not player.dead then
      room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonJustMove, manji.name, nil, true, player)
    end
  end,
})

manji:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    local target = ai.room:getPlayerById(tonumber(string.split(ai.data[2], ":")[3]))
    local player = ai.player
    local ret, benefit = player.ai:askToChooseCards({
      cards = target:getCardIds("he"),
      skill_name = self.skill_name,
      data = {
        min = 1,
        max = 1,
        toArea = Card.DiscardPile,
        reason = fk.ReasonDiscard,
        proposer = player,
      },
    })
    return ai:getBenefitOfEvents(function(logic)
      logic:throwCard(ret, self.skill_name, target, player)
      logic:obtainCard(ai.player, ret, false, fk.ReasonPrey, ai.player, self.skill_name)
    end) >= 0
  end,
})

return manji
