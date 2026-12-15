
local yushou = fk.CreateSkill {
  name = "yushou",
}

Fk:loadTranslationTable{
  ["yushou"] = "驭兽",
  [":yushou"] = "出牌阶段开始时，你可以视为使用一张【南蛮入侵】。",

  ["#yushou-invoke"] = "驭兽：你可以视为使用一张【南蛮入侵】",
}

yushou:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yushou.name) and player.phase == Player.Play and
      #Fk:cloneCard("savage_assault"):getDefaultTarget(player) > 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = yushou.name,
      prompt = "#yushou-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = Fk:cloneCard("savage_assault")
    card.skillName = yushou.name
    local targets = card:getDefaultTarget(player)
    if #targets > 0 then
      room:useVirtualCard("savage_assault", nil, player, targets, yushou.name)
    end
  end,
})

yushou:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    local card = Fk:cloneCard("savage_assault")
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

return yushou
