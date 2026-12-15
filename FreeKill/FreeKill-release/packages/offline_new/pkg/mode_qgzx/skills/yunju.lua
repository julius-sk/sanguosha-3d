
local yunju = fk.CreateSkill({
  name = "ofl_qg__yunju",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["ofl_qg__yunju"] = "云飓",
  [":ofl_qg__yunju"] = "锁定技，敌方角色的回合结束时，你弃置其一张手牌。",

  ["#ofl_qg__yunju-discard"] = "云飓：弃置 %dest 一张手牌",
}

yunju:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(yunju.name) and
      player:isEnemy(target) and not target:isKongcheng()
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToChooseCard(player, {
      target = target,
      flag = "h",
      skill_name = yunju.name,
      prompt = "#ofl_qg__yunju-discard::"..target.id,
    })
    room:throwCard(card, yunju.name, target, player)
  end,
})

return yunju
