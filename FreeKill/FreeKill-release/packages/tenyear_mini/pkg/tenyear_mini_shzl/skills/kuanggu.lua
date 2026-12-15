
local kuanggu = fk.CreateSkill{
  name = "ty_m__kuanggu",
}

Fk:loadTranslationTable {
  ["ty_m__kuanggu"] = "狂骨",
  [":ty_m__kuanggu"] = "当你对一名角色造成1点伤害后，若你与其的距离小于等于1，你可以选择一项：1.回复1点体力；2.摸一张牌。",

  ["$ty_m__kuanggu1"] = "",
  ["$ty_m__kuanggu2"] = "",
}

kuanggu:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuanggu.name) and
      (data.extra_data or {}).kuangguCheck
  end,
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = { "draw1", "Cancel" }
    if player:getMark("@ty_m__qimou-turn") > 0 and
      data.card and data.card.trueName == "slash" then
      choices[1] = "draw2"
    end
    if player:isWounded() then
      table.insert(choices, 2, "recover")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = kuanggu.name,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "recover" then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = kuanggu.name
      }
    elseif choice == "draw1" then
      player:drawCards(1, kuanggu.name)
    elseif choice == "draw2" then
      player:drawCards(2, kuanggu.name)
    end
  end,
})

kuanggu:addEffect(fk.BeforeHpChanged, {
  can_refresh = function(self, event, target, player, data)
    if data.damageEvent and player == data.damageEvent.from and player:compareDistance(target, 2, "<") then
      return true
    end
  end,
  on_refresh = function(self, event, target, player, data)
    data.damageEvent.extra_data = data.damageEvent.extra_data or {}
    data.damageEvent.extra_data.kuangguCheck = true
  end,
})

return kuanggu