
local fenwei = fk.CreateSkill{
  name = "sx__fenwei",
}

Fk:loadTranslationTable{
  ["sx__fenwei"] = "奋威",
  [":sx__fenwei"] = "限定技，当一张锦囊牌指定目标后，若此牌目标数大于1，你可以令此牌对其中任意名目标角色无效。",
}

fenwei:addEffect(fk.TargetSpecified, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fenwei.name) and
      data.card.type == Card.TypeTrick and data.firstTarget and #data.use.tos > 1 and
      player:usedSkillTimes(fenwei.name, Player.HistoryRound) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = data.use.tos,
      min_num = 1,
      max_num = #data.tos,
      prompt = "#fenwei-choose:::"..data.card:toLogString(),
      skill_name = fenwei.name,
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

return fenwei
