
local danjue = fk.CreateSkill {
  name = "danjue",
}

Fk:loadTranslationTable{
  ["danjue"] = "胆决",
  [":danjue"] = "与你距离1以内的角色成为【杀】的目标后，你可以令此【杀】不计次数，然后目标摸一张牌并可以交给你一张牌。",

  ["#danjue-self"] = "胆决：你可以令 %src 使用的【杀】不计次数，你摸一张牌",
  ["#danjue-invoke"] = "胆决：你可以令 %src 使用的【杀】不计次数，%dest 摸一张牌且可以交给你一张牌",
  ["#danjue-give"] = "胆决：你可以交给 %src 一张牌",
}

danjue:addEffect(fk.TargetConfirmed, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(danjue.name) and
      data.card.trueName == "slash" and target:compareDistance(player, 1, "<=")
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    if target == player then
      if room:askToSkillInvoke(player, {
        skill_name = danjue.name,
        prompt = "#danjue-self:"..data.from.id,
      }) then
        event:setCostData(self, { tos = { target } })
        return true
      end
    elseif room:askToSkillInvoke(player, {
      skill_name = danjue.name,
      prompt = "#danjue-invoke:"..data.from.id..":"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if not data.use.extraUse then
      data.from:addCardUseHistory(data.card.trueName, -1)
      data.use.extraUse = true
    end
    target:drawCards(1, danjue.name)
    if target == player or target:isNude() or player.dead then return end
    local card = room:askToCards(target, {
      skill_name = danjue.name,
      min_num = 1,
      max_num = 1,
      prompt = "#danjue-give:"..player.id,
      include_equip = true,
      cancelable = true,
    })
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, danjue.name, nil, false, target)
    end
  end,
})

return danjue
