
local hongyic = fk.CreateSkill {
  name = "ofl_shi__hongyic",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_shi__hongyic"] = "弘毅",
  [":ofl_shi__hongyic"] = "锁定技，你的准备阶段和结束阶段，摸X张牌（X为你本轮造成和受到伤害的总次数）。",

  ["$ofl_shi__hongyic1"] = "路虽千里，行则将至。",
  ["$ofl_shi__hongyic2"] = "纵具万险，亦须一试。",
  ["$ofl_shi__hongyic3"] = "非弘不能胜其重，非毅无以至其远。",
  ["$ofl_shi__hongyic4"] = "士不可以不弘毅，任重而道远。",
}

hongyic:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hongyic.name) and
      (player.phase == Player.Start or player.phase == Player.Finish) and
      #player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == player or e.data.to == player
      end, Player.HistoryRound) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    room.logic:getActualDamageEvents(1, function (e)
      if e.data.from == player then
        n = n + 1
      end
      if e.data.to == player then
        n = n + 1
      end
    end, Player.HistoryRound)
    player:drawCards(n, hongyic.name)
  end,
})

return hongyic
