
local hongyuan = fk.CreateSkill {
  name = "ty_m__hongyuan",
}

Fk:loadTranslationTable{
  ["ty_m__hongyuan"] = "弘援",
  [":ty_m__hongyuan"] = "摸牌阶段，你可以令至多两名其他角色各摸一张牌。",

  ["#ty_m__hongyuan-choose"] = "弘援：你可以令至多两名其他角色各摸一张牌",

  ["$ty_m__hongyuan1"] = "诸将莫慌，粮草已到。",
  ["$ty_m__hongyuan2"] = "自舍其身，施于天下。",
}

hongyuan:addEffect(fk.DrawNCards, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hongyuan.name) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 2,
      prompt = "#ty_m__hongyuan-choose",
      skill_name = hongyuan.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.ty_m__hongyuan = event:getCostData(self).tos
  end,
})

hongyuan:addEffect(fk.AfterDrawNCards, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.extra_data and data.extra_data.ty_m__hongyuan
  end,
  on_use = function(self, event, target, player, data)
    local tos = table.simpleClone(data.extra_data.ty_m__hongyuan)
    for _, p in ipairs(tos) do
      if not p.dead then
        p:drawCards(1, hongyuan.name)
      end
    end
  end,
})

return hongyuan
