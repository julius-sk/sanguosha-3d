local tongji = fk.CreateSkill{
  name = "mini__tongji",
}

Fk:loadTranslationTable{
  ["mini__tongji"] = "同疾",
  [":mini__tongji"] = "当其他角色成为【杀】的目标时，若你在其攻击范围内且你不是此【杀】的使用者，其可以交给你一张牌，将此【杀】转移给你。",

  ["#mini__tongji-invoke"] = "同疾：你可以交给 %src 一张牌，将【杀】转移给其",

  ["$mini__tongji1"] = "放肆！汝等可将朕放在眼里？",
  ["$mini__tongji2"] = "逆臣贼子！逆臣贼子！",
}

tongji:addEffect(fk.TargetConfirming, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(tongji.name) and data.card.trueName == "slash" and
      target:inMyAttackRange(player) and data.from ~= player and not target:isNude() and
      not table.contains(data.use.tos, player) and not data.cancelled and
      not data.from:isProhibited(player, data.card)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local card = room:askToCards(target, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = tongji.name,
      prompt = "#mini__tongji-invoke:"..player.id,
      cancelable = true,
    })
    if #card > 0 then
      event:setCostData(self, {cards = card})
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:doIndicate(target, {player})
    room:moveCardTo(event:getCostData(self).cards, Card.PlayerHand, player, fk.ReasonGive, tongji.name, nil, false, target)
    if data:cancelCurrentTarget() then
      data:addTarget(player)
    end
  end,
})

return tongji
