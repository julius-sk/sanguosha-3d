
local lexuan = fk.CreateSkill{
  name = "ofl__weisi_lexuan&",
}

Fk:loadTranslationTable{
  ["ofl__weisi_lexuan&"] = "乐县",
  [":ofl__weisi_lexuan&"] = "当一张多目标牌生效前，你可以令此牌对其中任意名角色无效。",

  ["#ofl__weisi_lexuan-choose"] = "乐县：你可以令此%arg对任意个目标无效",
}

lexuan:addEffect(fk.TargetSpecified, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return table.contains(player:getTableMark("@[ofl__weisi]"), lexuan.name) and
      (data.firstTarget and #data.use.tos > 1)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = data.use.tos,
      min_num = 1,
      max_num = #data.tos,
      prompt = "#ofl__weisi_lexuan-choose:::"..data.card:toLogString(),
      skill_name = lexuan.name,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:setNullified(event:getCostData(self).tos)
  end,
})

return lexuan
