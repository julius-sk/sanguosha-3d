
local jixi = fk.CreateSkill {
  name = "ofl_shi2__jixi",
}

Fk:loadTranslationTable{
  ["ofl_shi2__jixi"] = "急袭",
  [":ofl_shi2__jixi"] = "其他角色的回合结束时，你可以弃置其一张牌，视为对其使用一张【顺手牵羊】。",

  ["#ofl_shi2__jixi-invoke"] = "急袭：你可以弃置 %dest 一张牌，视为对其使用【顺手牵羊】",

  ["$ofl_shi2__jixi1"] = "如此险招，蜀汉怎可识破。",
  ["$ofl_shi2__jixi2"] = "全军轻身上阵，打其措手不及。",
}

jixi:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(jixi.name) and
      not target:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = jixi.name,
      prompt = "#ofl_shi2__jixi-invoke::" .. target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToChooseCard(player, {
      target = target,
      flag = "he",
      skill_name = jixi.name,
    })
    room:throwCard(card, jixi.name, target, player)
    if player.dead or target.dead then return end
    if player:canUseTo(Fk:cloneCard("snatch", nil, nil, jixi.name), target, { bypass_distances = true }) then
      room:useVirtualCard("snatch", nil, player, target, jixi.name)
    end
  end,
})

return jixi
