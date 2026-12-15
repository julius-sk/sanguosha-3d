
local manlve = fk.CreateSkill{
  name = "manlve",
}

Fk:loadTranslationTable{
  ["manlve"] = "蛮略",
  [":manlve"] = "你使用【杀】时，可以选择一项：1.此【杀】无次数限制且伤害-1，此【杀】结算后你摸一张牌；"..
  "2.此【杀】伤害至多+X（X为你选择伤害-1的次数，每加1点消耗一次）。"..
  "若有角色抵消了你伤害为0的【杀】，你摸一张牌。",

  ["#manlve-invoke"] = "蛮略：你可以改变此【杀】的伤害，若选择-1，此【杀】不计次数且结算后你摸一张牌",

  ["$manlve1"] = "",
  ["$manlve2"] = "",
}

manlve:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(manlve.name) and
      data.card.trueName == "slash"
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = { "-1" }
    if player:getMark(manlve.name) > 0 then
      for i = 1, player:getMark(manlve.name) do
        table.insert(choices, "+"..i)
      end
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = manlve.name,
      prompt = "#manlve-invoke",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "-1" then
      room:addPlayerMark(player, manlve.name, 1)
      if not data.extraUse then
        player:addCardUseHistory(data.card.trueName, -1)
        data.extraUse = true
      end
      data.additionalDamage = (data.additionalDamage or 0) - 1
      data.extra_data = data.extra_data or {}
      data.extra_data.manlve = player
    else
      local n = math.floor(tonumber(string.sub(choice, 2)))
      room:removePlayerMark(player, manlve.name, n)
      data.additionalDamage = (data.additionalDamage or 0) + n
    end
  end,
})

manlve:addEffect(fk.CardEffectCancelledOut, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(manlve.name) and
      data.card.trueName == "slash" and (data.additionalDamage or 0) < 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, manlve.name)
  end,
})

manlve:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return not player.dead and data.extra_data and data.extra_data.manlve == player
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, manlve.name)
  end,
})

return manlve
