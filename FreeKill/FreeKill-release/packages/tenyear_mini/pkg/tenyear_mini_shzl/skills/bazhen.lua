
local bazhen = fk.CreateSkill {
  name = "ty_m__bazhen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ty_m__bazhen"] = "八阵",
  [":ty_m__bazhen"] = "锁定技，若你的装备区里没有防具牌，你视为装备着【八卦阵】。你可以获得你【八卦阵】判定生效后的黑色判定牌。",

  ["#ty_m__bazhen-prey"] = "八阵：是否获得判定牌？",

  ["$ty_m__bazhen1"] = "",
  ["$ty_m__bazhen2"] = "",
}

local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:broadcastPlaySound("./packages/standard_cards/audio/card/eight_diagram")
    room:setEmotion(player, "./packages/standard_cards/image/anim/eight_diagram")
    local skill = Fk.skills["#eight_diagram_skill"]
    skill:use(event, target, player, data)
  end,
}

bazhen:addEffect(fk.AskForCardUse, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bazhen.name) and not player:isFakeSkill(self) and
      (data.pattern and Exppattern:Parse(data.pattern):matchExp("jink|0|nosuit|none")) and
      #player:getEquipments(Card.SubtypeArmor) == 0 and not player:prohibitUse(Fk:cloneCard("jink")) 
      and (data.extraData == {} or data.extraData.not_passive ~= true) and
      Fk.skills["#eight_diagram_skill"] ~= nil and Fk.skills["#eight_diagram_skill"]:isEffectable(player)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = bazhen.name,
    })
  end,
  on_use = spec.on_use,
})

bazhen:addEffect(fk.AskForCardResponse, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bazhen.name) and not player:isFakeSkill(self) and
      Exppattern:Parse(data.pattern):matchExp("jink|0|nosuit|none") and
      not player:prohibitResponse(Fk:cloneCard("jink")) and
      not player:getEquipment(Card.SubtypeArmor)
      and Fk.skills["#eight_diagram_skill"] ~= nil and Fk.skills["#eight_diagram_skill"]:isEffectable(player)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = bazhen.name,
    })
  end,
  on_use = spec.on_use,
})

bazhen:addEffect(fk.FinishJudge, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bazhen.name) and
      data.reason == "#eight_diagram_skill" and
      data.card and data.card.color == Card.Black and
      player.room:getCardArea(data.card) == Card.Processing
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = bazhen.name,
      prompt = "#ty_m__bazhen-prey",
    }) then
      room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, bazhen.name, nil, false, player)
    end
  end,
})

bazhen:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    return ai:getBenefitOfEvents(function(logic)
      logic:judge({
        who = ai.player,
        reason = "#eight_diagram_skill",
        pattern = ".",
      })
    end) >= -100
  end,
})

return bazhen
