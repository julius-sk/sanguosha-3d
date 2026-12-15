
local qizhi = fk.CreateSkill {
  name = "ofl_ex__qizhi",
}

Fk:loadTranslationTable{
  ["ofl_ex__qizhi"] = "奇制",
  [":ofl_ex__qizhi"] = "当你使用牌指定目标后，你可以令你与一名非目标角色依次弃置一张牌，然后各摸一张牌。",

  ["#ofl_ex__qizhi-choose"] = "奇制：你可以与一名角色各弃置一张牌，然后各摸一张牌",
}

qizhi:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qizhi.name) and
      data.firstTarget and not player:isNude() and
      table.find(player.room:getAlivePlayers(false), function (p)
        return not p:isNude() and not table.contains(data.use.tos, p)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(false), function (p)
      return not p:isNude() and not table.contains(data.use.tos, p)
    end)
    if not table.find(player:getCardIds("he"), function (id)
        return not player:prohibitDiscard(id)
      end) then
      room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = qizhi.name,
        pattern = "false",
        prompt = "#ofl_ex__qizhi-choose",
        cancelable = true,
      })
      return
    end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = qizhi.name,
      prompt = "#ofl_ex__qizhi-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
      end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local yes1, yes2 = false, false
    yes1 = #room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = qizhi.name,
      cancelable = false,
    }) > 0
    if not to.dead then
      yes2 = #room:askToDiscard(to, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = qizhi.name,
        cancelable = false,
      }) > 0
    end
    if yes1 and not player.dead then
      player:drawCards(1, qizhi.name)
    end
    if yes2 and not to.dead then
      to:drawCards(1, qizhi.name)
    end
  end,
})

return qizhi
