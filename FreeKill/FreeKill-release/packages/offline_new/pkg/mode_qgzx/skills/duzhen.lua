
local duzhen = fk.CreateSkill({
  name = "ofl_qg__duzhen",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["ofl_qg__duzhen"] = "毒针",
  [":ofl_qg__duzhen"] = "锁定技，你的回合内，当你使用牌指定敌方角色为唯一目标后，你弃置其一张牌（须优先弃置装备区的牌）。",

  ["#ofl_qg__duzhen-discard"] = "毒针：弃置 %dest 一张牌",
}

duzhen:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(duzhen.name) and
      player.room:getCurrent() == player and data:isOnlyTarget(data.to) and player:isEnemy(data.to) and not data.to:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToChooseCard(player, {
      target = data.to,
      flag = #data.to:getCardIds("e") > 0 and "e" or "h",
      skill_name = duzhen.name,
      prompt = "#ofl_qg__duzhen-discard::"..data.to.id,
    })
    room:throwCard(card, duzhen.name, data.to, player)
  end,
})

return duzhen
