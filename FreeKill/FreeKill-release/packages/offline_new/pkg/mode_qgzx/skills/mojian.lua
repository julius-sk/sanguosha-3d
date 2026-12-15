
local mojian = fk.CreateSkill {
  name = "mojian",
}

Fk:loadTranslationTable{
  ["mojian"] = "魔箭",
  [":mojian"] = "出牌阶段开始时，你可以视为使用一张【南蛮入侵】。",

  ["#mojian-invoke"] = "魔箭：你可以视为使用一张【南蛮入侵】",
}

mojian:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mojian.name) and player.phase == Player.Play and
      #Fk:cloneCard("archery_attack"):getDefaultTarget(player) > 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = mojian.name,
      prompt = "#mojian-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = Fk:cloneCard("archery_attack")
    card.skillName = mojian.name
    local targets = card:getDefaultTarget(player)
    if #targets > 0 then
      room:useVirtualCard("archery_attack", nil, player, targets, mojian.name)
    end
  end,
})

mojian:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    local card = Fk:cloneCard("archery_attack")
    card.skillName = self.skill_name
    local targets = card:getDefaultTarget(ai.player)
    return ai:getBenefitOfEvents(function(logic)
      logic:useCard({
        from = ai.player,
        tos = targets,
        card = card,
      })
    end) >= 0
  end,
})

return mojian
