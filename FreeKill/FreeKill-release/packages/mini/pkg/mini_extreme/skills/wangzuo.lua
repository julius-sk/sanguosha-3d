
local wangzuo = fk.CreateSkill {
  name = "mini_wangzuo",
}

Fk:loadTranslationTable{
  ["mini_wangzuo"] = "王佐",
  [":mini_wangzuo"] = "每回合限一次，你可跳过摸牌阶段、出牌阶段或弃牌阶段，然后令一名其他角色执行一个对应的额外阶段。",

  ["#mini_wangzuo-ask"] = "王佐：你可以跳过%arg，令一名其他角色执行一个此阶段",

  ["$mini_wangzuo1"] = "扶汉忠节守，佐王定策成。",
  ["$mini_wangzuo2"] = "平乱锄奸，以匡社稷。",
}

wangzuo:addEffect(fk.EventPhaseChanging, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return
      player == target and
      player:hasSkill(wangzuo.name) and
      not data.skipped and
      data.phase > Player.Judge and
      data.phase < Player.Finish and
      player:usedSkillTimes(wangzuo.name) == 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#mini_wangzuo-ask:::" .. Util.PhaseStrMapper(data.phase),
      skill_name = wangzuo.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    data.skipped = true
    event:getCostData(self).tos[1]:gainAnExtraPhase(data.phase)
  end,
})

return wangzuo
