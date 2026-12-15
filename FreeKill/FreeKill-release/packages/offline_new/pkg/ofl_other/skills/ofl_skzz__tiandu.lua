
local tiandu = fk.CreateSkill {
  name = "ofl_skzz__tiandu",
}

Fk:loadTranslationTable{
  ["ofl_skzz__tiandu"] = "天妒",
  [":ofl_skzz__tiandu"] = "当一名角色判定牌生效后，你可以获得之，"..
  "若此牌为♠或该角色不为你，你受到1点无来源伤害。",

  ["#ofl_skzz__tiandu-invoke"] = "天妒：你可以获得此判定牌",
  ["#ofl_skzz__tiandu-damage"] = "天妒：你可以获得此判定牌并受到1点伤害",

  ["$ofl_skzz__tiandu1"] = "木秀于林，风必摧之。",
  ["$ofl_skzz__tiandu2"] = "虽为神兽，亦须循天道而行。",
}

tiandu:addEffect(fk.FinishJudge, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tiandu.name) and
      data.card and player.room:getCardArea(data.card) == Card.Processing
  end,
  on_cost = function (self, event, target, player, data)
    local prompt = "#ofl_skzz__tiandu-invoke"
    if target ~= player or data.card.suit == Card.Spade then
      prompt = "#ofl_skzz__tiandu-damage"
    end
    return player.room:askToSkillInvoke(player, {
      skill_name = tiandu.name,
      prompt = prompt,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local yes = target ~= player or data.card.suit == Card.Spade
    room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, tiandu.name, nil, true, player)
    if yes and not player.dead then
      room:damage{
        to = player,
        damage = 1,
        skillName = tiandu.name,
      }
    end
  end,
})

tiandu:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    local data = ai.room.logic:getCurrentEvent().data
    return ai:getBenefitOfEvents(function(logic)
      logic:obtainCard(ai.player, data.card, true, fk.ReasonJustMove, ai.player, tiandu.name)
      if data.who ~= ai.player or data.card.suit == Card.Spade then
        logic:damage{
          to = ai.player,
          damage = 1,
          skillName = tiandu.name,
        }
      end
    end) >= 0
  end,
})

return tiandu
