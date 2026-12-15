
local qiangzheng = fk.CreateSkill {
  name = "qiangzheng",
}

Fk:loadTranslationTable{
  ["qiangzheng"] = "强征",
  [":qiangzheng"] = "结束阶段，你可以获得所有其他角色各一张手牌。",

  ["#qiangzheng-invoke"] = "强征：你可以获得所有其他角色各一张手牌。",
}

qiangzheng:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(qiangzheng.name) and player.phase == Player.Finish and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not p:isKongcheng()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = qiangzheng.name,
      prompt = "#qiangzheng-invoke",
    }) then
      event:setCostData(self, { tos = room:getOtherPlayers(player) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p:isKongcheng() then
        local id = room:askToChooseCard(player, {
          target = p,
          flag = "h",
          skill_name = qiangzheng.name,
        })
        room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, qiangzheng.name, nil, false, player)
        if player.dead then return end
      end
    end
  end,
})

qiangzheng:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    local player = ai.player
    return ai:getBenefitOfEvents(function(logic)
      for _, p in ipairs(ai.room:getOtherPlayers(player)) do
        local ret, _ = ai:askToChooseCards({
          cards = p:getCardIds("h"),
          skill_name = qiangzheng.name,
          data = {
            toArea = Card.PlayerHand,
            target = ai.player,
            reason = fk.ReasonPrey,
            proposer = ai.player,
          }
        })
        logic:obtainCard(ai.player, ret, false, fk.ReasonPrey, ai.player, qiangzheng.name)
      end
    end) > 0
  end,
})

return qiangzheng
