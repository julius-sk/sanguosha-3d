
local fujiy = fk.CreateSkill {
  name = "ofl_shi__fujiy",
}

Fk:loadTranslationTable{
  ["ofl_shi__fujiy"] = "符济",
  [":ofl_shi__fujiy"] = "每轮开始时，你可以摸X张牌，然后令至多X名角色获得以下效果直到本轮结束：每回合首次使用牌时，"..
  "若此牌为【杀】，则伤害+1；若此牌为【闪】，则摸两张牌（X为存活角色数）。",

  ["#ofl_shi__fujiy-choose"] = "符济：选择任意名角色，本轮每回合首次使用【杀】或【闪】时获得效果",
  ["@@ofl_shi__fujiy-round"] = "符济",

  ["$ofl_shi__fujiy1"] = "此符上格神明，下通幽府，有诸般之神效。",
  ["$ofl_shi__fujiy2"] = "吾所书之符尚可鞭笞百鬼，更况些许小疾。",
  ["$ofl_shi__fujiy3"] = "得天意者寿，失天意者亡。",
  ["$ofl_shi__fujiy4"] = "天者养人命，地者养人形。",
  ["$ofl_shi__fujiy5"] = "天地有常法，不失铢分也。",
}

fujiy:addEffect(fk.RoundStart, {
  anim_type = "drawcard",
  audio_index = { 1, 2 },
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fujiy.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(#room:getAlivePlayers(false), fujiy.name)
    if player.dead then return end
      local tos = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 20,
        targets = room:getAlivePlayers(false),
        skill_name = fujiy.name,
        prompt = "#ofl_shi__fujiy-choose",
        cancelable = true,
      })
      if #tos > 0 then
        for _, p in ipairs(tos) do
          room:setPlayerMark(p, "@@ofl_shi__fujiy-round", 1)
        end
      end
  end,
})

fujiy:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  audio_index = { 3, 4, 5 },
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and player:getMark("@@ofl_shi__fujiy-round") > 0 and
      (data.card.trueName == "slash" or data.card.trueName == "jink") then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        return e.data.from == player
      end, Player.HistoryTurn)
      return #use_events == 1 and use_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    if data.card.trueName == "slash" then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    else
      player:drawCards(2, fujiy.name)
    end
  end,
})

return fujiy
