
local xiugeng = fk.CreateSkill {
  name = "ofl_shi__xiugeng",
}

Fk:loadTranslationTable{
  ["ofl_shi__xiugeng"] = "修耕",
  [":ofl_shi__xiugeng"] = "回合开始时，你可以选择两名角色，这些角色的摸牌阶段额外摸两张牌，且手牌上限+1。",

  ["#ofl_shi__xiugeng-choose"] = "修耕：选择两名角色，这些角色摸牌数+2、手牌上限+1",
  ["@ofl_shi__xiugeng"] = "修耕",

  ["$ofl_shi__xiugeng1"] = "百姓乐业之时，海晏河清之日。",
  ["$ofl_shi__xiugeng2"] = "开荒屯田，尤需因地制宜。",
  ["$ofl_shi__xiugeng3"] = "粮草充盈，军马无需后顾。",
  ["$ofl_shi__xiugeng4"] = "如此上可解粮草之困，下可除流民之弊。",
}

xiugeng:addEffect(fk.TurnStart, {
  anim_type = "support",
  audio_index = { 1, 2 },
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiugeng.name) and
      #player.room:getAlivePlayers(false) > 1
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      min_num = 2,
      max_num = 2,
      targets = player.room:getAlivePlayers(false),
      skill_name = xiugeng.name,
      prompt = "#ofl_shi__xiugeng-choose",
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(event:getCostData(self).tos) do
      player.room:addPlayerMark(p, "@ofl_shi__xiugeng", 1)
    end
  end,
})

xiugeng:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  audio_index = { 3, 4 },
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@ofl_shi__xiugeng") > 0
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + 2 * player:getMark("@ofl_shi__xiugeng")
  end,
})

xiugeng:addEffect("maxcards", {
  correct_func = function (self, player)
    return player:getMark("@ofl_shi__xiugeng")
  end,
})

return xiugeng
