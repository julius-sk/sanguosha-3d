-- General: tj106__jiehuangyueying (界黄月英)  Skill: tj106__linglong (玲珑)
-- adapted from sp/pkg/sp_jsp/skills/linglong.lua and standard_ex/pkg/general/skills/qicai.lua (GPL-3.0)
local skill = fk.CreateSkill {
  name = "tj106__linglong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj106__linglong"] = "玲珑",
  [":tj106__linglong"] = "锁定技，若你的装备区里没有防具牌时你视为装备着【八卦阵】；你使用锦囊牌无距离限制，其他角色不能弃置你装备区里的武器牌和防具牌。",
}

local spec = {
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = skill.name,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:broadcastPlaySound("./packages/standard_cards/audio/card/eight_diagram")
    room:setEmotion(player, "./packages/standard_cards/image/anim/eight_diagram")
    local eight_diagram = Fk.skills["#eight_diagram_skill"]
    eight_diagram:use(event, target, player, data)
  end,
}

skill:addEffect(fk.AskForCardUse, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and not player:isFakeSkill(self) and
      (data.pattern and Exppattern:Parse(data.pattern):matchExp("jink|0|nosuit|none")) and
      #player:getEquipments(Card.SubtypeArmor) == 0 and not player:prohibitUse(Fk:cloneCard("jink")) and
      (data.extraData == nil or data.extraData.not_passive ~= true) and
      Fk.skills["#eight_diagram_skill"] ~= nil and Fk.skills["#eight_diagram_skill"]:isEffectable(player)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

skill:addEffect(fk.AskForCardResponse, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and not player:isFakeSkill(self) and
      (data.pattern and Exppattern:Parse(data.pattern):matchExp("jink|0|nosuit|none")) and
      #player:getEquipments(Card.SubtypeArmor) == 0 and not player:prohibitResponse(Fk:cloneCard("jink")) and
      Fk.skills["#eight_diagram_skill"] ~= nil and Fk.skills["#eight_diagram_skill"]:isEffectable(player)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

skill:addEffect("targetmod", {
  bypass_distances = function(self, player, skill_, card)
    return player:hasSkill(skill.name) and card and card.type == Card.TypeTrick
  end,
})

local protected = { Card.SubtypeWeapon, Card.SubtypeArmor }

skill:addEffect(fk.BeforeCardsMove, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(skill.name) then return false end
    for _, move in ipairs(data) do
      if move.from == player and move.moveReason == fk.ReasonDiscard and move.proposer ~= player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerEquip and
            table.contains(protected, Fk:getCardById(info.cardId).sub_type) then
            return true
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local ids = {}
    for _, move in ipairs(data) do
      if move.from == player and move.moveReason == fk.ReasonDiscard and move.proposer ~= player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerEquip and
            table.contains(protected, Fk:getCardById(info.cardId).sub_type) then
            table.insertIfNeed(ids, info.cardId)
          end
        end
      end
    end
    player.room:cancelMove(data, ids)
  end,
})

-- AI：视为【八卦阵】的判定总是发动（判定不消耗任何东西）。
skill:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return skill
