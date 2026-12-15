
local xiansis = fk.CreateSkill({
  name = "xiansis",
})

Fk:loadTranslationTable{
  ["xiansis"] = "弦思",
  [":xiansis"] = "每轮开始时，你选择一种颜色，然后本轮你使用此颜色的手牌后，你可以摸两张牌，然后弃置X张牌（X为本轮你此前因此摸牌的次数）。",

  ["@xiansis-round"] = "弦思",
  ["#xiansis-choice"] = "弦思：选择一种颜色，本轮使用此颜色的手牌后可以摸两张牌",
  ["#xiansis-draw"] = "弦思：你可以摸两张牌，然后弃%arg张牌",

  ["$xiansis1"] = "",
  ["$xiansis2"] = "",
}

xiansis:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(xiansis.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "black", "red" },
      skill_name = xiansis.name,
      prompt = "#xiansis-choice",
      cancelable = false,
    })
    room:setPlayerMark(player, "@xiansis-round", { choice, " ", 0 })
  end,
})

xiansis:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(xiansis.name) and
      data:isUsingHandcard(player) and data.card:getColorString() == player:getTableMark("@xiansis-round")[1]
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = xiansis.name,
      prompt = "#xiansis-draw:::"..player:getTableMark("@xiansis-round")[3]
    })
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark("@xiansis-round")
    local n = mark[3]
    mark[3] = n + 1
    room:setPlayerMark(player, "@xiansis-round", mark)
    player:drawCards(2, xiansis.name)
    if player.dead or n < 1 then return end
    room:askToDiscard(player, {
      min_num = n,
      max_num = n,
      include_equip = true,
      skill_name = xiansis.name,
      cancelable = false,
    })
  end,
})

return xiansis
