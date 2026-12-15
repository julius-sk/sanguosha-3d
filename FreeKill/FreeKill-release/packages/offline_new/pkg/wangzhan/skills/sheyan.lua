
local sheyan = fk.CreateSkill{
  name = "wzzz__sheyan",
}

Fk:loadTranslationTable{
  ["wzzz__sheyan"] = "舍宴",
  [":wzzz__sheyan"] = "当你成为普通锦囊牌的目标时，你可以令此牌增加一个目标（无距离限制），若此牌目标数大于1，你可以改为令此牌对其中一个目标无效。",

  ["#wzzz__sheyan-choose"] = "舍宴：你可以为%arg增加一个目标，或令此牌对一个目标无效",
  ["wzzz__sheyan_nullify"] = "对其无效",

  ["$wzzz__sheyan1"] = "公事为重，宴席不去也罢。",
  ["$wzzz__sheyan2"] = "还是改日吧。",
}

Fk:addTargetTip{
  name = sheyan.name,
  target_tip = function(self, player, to_select, selected, selected_cards, card, selectable, extra_data)
    if not selectable then return end
    if table.contains(extra_data.extra_data, to_select.id) then
      return "wzzz__sheyan_nullify"
    else
      return "@@AddTarget"
    end
  end,
}

sheyan:addEffect(fk.TargetConfirming, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(sheyan.name) and
      data.card:isCommonTrick() and not data.cancelled then
      if #data:getExtraTargets({ bypass_distances = true }) > 0 then
        return true
      end
      return #data.use.tos > 1
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = data:getExtraTargets({ bypass_distances = true })
    if #data.use.tos > 1 then
      table.insertTable(targets, data.use.tos)
    end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = sheyan.name,
      prompt = "#wzzz__sheyan-choose:::"..data.card:toLogString(),
      cancelable = true,
      extra_data = table.map(data.use.tos, Util.IdMapper),
      target_tip_name = sheyan.name,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    if table.contains(data.use.tos, to) then
      data:setNullified(to)
    else
      data:addTarget(to)
    end
  end,
})

return sheyan
