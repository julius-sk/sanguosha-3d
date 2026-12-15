
local fuxil = fk.CreateSkill {
  name = "fuxil",
  tags = { "Confront" },
}

Fk:loadTranslationTable{
  ["fuxil"] = "复袭",
  [":fuxil"] = "<a href='ctzy__confront'>对弈技</a>，结束阶段，若你本回合造成过伤害，你可以视为使用一张【决斗】。",

  ["#fuxil-use"] = "复袭：你可以视为使用一张【决斗】",
}

fuxil:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuxil.name) and player.phase == Player.Finish and
      #player.room:getAlivePlayers(false) == 2 and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == player
      end) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseVirtualCard(player, {
      name = "duel",
      skill_name = fuxil.name,
      prompt = "#fuxil-use",
      cancelable = true,
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

return fuxil
