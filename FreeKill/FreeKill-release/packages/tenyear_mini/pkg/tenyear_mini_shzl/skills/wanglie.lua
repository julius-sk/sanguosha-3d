
local wanglie = fk.CreateSkill {
  name = "ty_m__wangliec",
}

Fk:loadTranslationTable{
  ["ty_m__wangliec"] = "往烈",
  [":ty_m__wangliec"] = "出牌阶段，你使用的第一张牌无距离限制且不能被响应。"..
  "当你于出牌阶段使用一张牌时，你可以选择一项：1.令此牌伤害+1；2.摸两张牌。若如此做，本回合你不能再使用牌。",

  ["#ty_m__wangliec-invoke"] = "往烈：你可以选择一项，然后你本回合不能再使用牌",
  ["ty_m__wangliec_damage"] = "此牌伤害+1",
  ["@@ty_m__wangliec-turn"] = "往烈",

  ["$ty_m__wangliec1"] = "猛将之烈，统帅之所往。",
  ["$ty_m__wangliec2"] = "与子龙忠勇相往，猛烈相合。",
}

wanglie:addEffect(fk.CardUsing, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wanglie.name) and player.phase == Player.Play
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = { "draw2" }
    if data.card.is_damage_card then
      table.insert(choices, 1, "ty_m__wangliec_damage")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = wanglie.name,
      prompt = "#ty_m__wangliec-invoke",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@ty_m__wangliec-turn", 1)
    local choice = event:getCostData(self).choice
    if choice == "draw2" then
      player:drawCards(2, wanglie.name)
    else
      data.additionalDamage = (data.additionalDamage or 0) + 1
    end
  end,
})

wanglie:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(wanglie.name, true) and player.phase == Player.Play and
      player:getMark("ty_m__wangliec-phase") == 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "ty_m__wangliec-phase", 1)
    data:setDisresponsive()
  end,
})

wanglie:addEffect("targetmod", {
  bypass_distances =  function(self, player, skill, card, to)
    return player:hasSkill(wanglie.name) and player.phase == Player.Play and card and
      player:getMark("ty_m__wangliec-phase") == 0
  end,
})

wanglie:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return player:getMark("@@ty_m__wangliec-turn") > 0
  end,
})

return wanglie
