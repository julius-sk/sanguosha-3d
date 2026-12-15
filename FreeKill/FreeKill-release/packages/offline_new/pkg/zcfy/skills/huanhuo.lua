
local huanhuo = fk.CreateSkill {
  name = "sxfy__huanhuo",
}

Fk:loadTranslationTable{
  ["sxfy__huanhuo"] = "幻惑",
  [":sxfy__huanhuo"] = "摸牌阶段，你可以多摸两张牌，然后选择至多两名其他角色，这些角色段本轮首次使用牌时需弃置一张牌。",

  ["#sxfy__huanhuo-choose"] = "幻惑：选择至多两名其他角色，其本轮下次使用牌时需弃置一张牌",
  ["@sxfy__huanhuo-round"] = "幻惑",
}

huanhuo:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    data.n = data.n + 2
    data.extra_data = data.extra_data or {}
    data.extra_data.sxfy__huanhuo = true
  end,
})

huanhuo:addEffect(fk.AfterDrawNCards, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and
      data.extra_data and data.extra_data.sxfy__huanhuo and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player,{
      min_num = 1,
      max_num = 2,
      targets = room:getOtherPlayers(player, false),
      skill_name = huanhuo.name,
      prompt = "#sxfy__huanhuo-choose",
      cancelable = true,
    })
    if #tos > 0 then
      for _, p in ipairs(tos) do
        room:addPlayerMark(p, "@sxfy__huanhuo-round", 1)
      end
    end
  end,
})

huanhuo:addEffect(fk.CardUsing, {
  mute = true,
  is_delay_effect = true,
  trigger_times = function (self, event, target, player, data)
    return player:getMark("@sxfy__huanhuo-round")
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@sxfy__huanhuo-round") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@sxfy__huanhuo-round", 1)
    room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = huanhuo.name,
      cancelable = false,
    })
  end,
})

return huanhuo
