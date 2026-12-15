
local xunjix = fk.CreateSkill {
  name = "xunjix",
}

Fk:loadTranslationTable{
  ["xunjix"] = "迅击",
  [":xunjix"] = "每阶段你首次获得牌后，你可以视为使用一张无距离限制且不能被响应的基本牌。",

  ["#xunjix-use"] = "迅击：你可以视为使用一张无距离限制且不能被响应的基本牌",
}

xunjix:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(xunjix.name) and
      player:usedSkillTimes(xunjix.name, Player.HistoryPhase) == 0 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Player.Hand then
          return true
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseVirtualCard(player, {
      name = Fk:getAllCardNames("b"),
      skill_name = xunjix.name,
      prompt = "#xunjix-use",
      extra_data = {
        bypass_distances = true,
        bypass_times = true,
        extraUse = false,
      },
      skip = true,
    })
    if use then
      use.disresponsiveList = table.simpleClone(room.players)
      room:useCard(use)
    end
  end,
})

return xunjix
