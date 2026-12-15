
local juejian = fk.CreateSkill {
  name = "mini__juejian",
}

Fk:loadTranslationTable{
  ["mini__juejian"] = "决谏",
  [":mini__juejian"] = "当你成为【杀】的目标后，你可以令此【杀】无效，然后选择一项："..
  "1.你的下个回合摸牌阶段摸牌数-1（仅摸牌数大于0时可选）；2.失去此技能。",

  ["#mini__juejian-invoke"] = "决谏：你可以选择一项，令此%arg对你无效",
  ["mini__juejian_draw"] = "下个回合摸牌数-1",
  ["mini__juejian_skill"] = "失去“决谏”",

  ["$mini__juejian1"] = "",
  ["$mini__juejian2"] = "",
}

juejian:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juejian.name) and
      data.card.trueName == "slash"
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = { "mini__juejian_skill" }
    if player:getMark(juejian.name) < 2 then
      table.insert(choices, 1, "mini__juejian_draw")
    end
    local choice = room:askToChoice(player, {
      skill_name = juejian.name,
      prompt = "#mini__juejian-invoke:::"..data.card:toLogString(),
      choices = choices,
      all_choices = { "mini__juejian_draw", "mini__juejian_skill" },
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.use:setNullified()
    local choice = event:getCostData(self).choice
    if choice == "mini__juejian_draw" then
      room:addPlayerMark(player, juejian.name, 1)
    else
      room:handleAddLoseSkills(player, "-mini__juejian")
    end
  end,
})

juejian:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark(juejian.name) > 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "mini__juejian-turn", player:getMark(juejian.name))
    room:setPlayerMark(player, juejian.name, 0)
  end,
})

juejian:addEffect(fk.DrawNCards, {
  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    data.n = data.n - player:getMark("mini__juejian-turn")
  end,
})

return juejian
