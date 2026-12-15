
local fenwei = fk.CreateSkill{
  name = "ty_m__fenwei",
}

Fk:loadTranslationTable{
  ["ty_m__fenwei"] = "奋威",
  [":ty_m__fenwei"] = "每轮限一次，当一张锦囊牌指定多个目标后，你可以令此牌对其中任意个目标无效。",

  ["$ty_m__fenwei1"] = "",
  ["$ty_m__fenwei2"] = "",
}

fenwei:addEffect(fk.TargetSpecified, {
  anim_type = "defensive",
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
      max_num = #data.use.tos,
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
