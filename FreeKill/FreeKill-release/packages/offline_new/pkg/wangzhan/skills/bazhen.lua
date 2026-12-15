
local bazhen = fk.CreateSkill {
  name = "wzzz__bazhen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__bazhen"] = "八阵",
  [":wzzz__bazhen"] = "锁定技，若你的装备区里没有防具牌，你视为装备着【八卦阵】。你的【八卦阵】判定失效时，你摸一张牌。",

  ["$wzzz__bazhen1"] = "八卦四象，阴阳运转。",
  ["$wzzz__bazhen2"] = "离火艮山，皆随我用。",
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
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bazhen.name) and
      data.reason == "#eight_diagram_skill" and not data:matchPattern()
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, bazhen.name)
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
