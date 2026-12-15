
local yiji = fk.CreateSkill{
  name = "wzzz__yiji",
}

Fk:loadTranslationTable{
  ["wzzz__yiji"] = "遗计",
  [":wzzz__yiji"] = "当你受到1点伤害后，你可以摸两张牌，然后你可以将至多两张手牌分配给一至两名其他角色。"..
  "当你每轮首次进入濒死状态时，你可以摸一张牌，然后你可以将一张手牌交给一名其他角色。",

  ["#wzzz__yiji-give"] = "遗计：你可以将至多%arg张手牌分配给其他角色",

  ["$wzzz__yiji1"] = "隔岸观火，坐定天下。",
  ["$wzzz__yiji2"] = "敌群之计，我早有所料。",
}

yiji:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(2, yiji.name)
    if player.dead or player:isKongcheng() or #room:getOtherPlayers(player, false) == 0 then return end
    room:askToYiji(player, {
      cards = player:getCardIds("h"),
      targets = room:getOtherPlayers(player, false),
      skill_name = yiji.name,
      min_num = 0,
      max_num = 2,
      prompt = "#wzzz__yiji-give:::2",
    })
  end,
})

yiji:addEffect(fk.EnterDying, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(yiji.name) then
      local room = player.room
      local logic = room.logic
      local dying_event = logic:getCurrentEvent():findParent(GameEvent.Dying, true)
      if dying_event == nil then return false end
      local mark = player:getMark("wzzz__yiji-round")
      if mark == 0 then
        logic:getEventsOfScope(GameEvent.Dying, 1, function (e)
          local dying = e.data
          if dying.who == player then
            mark = e.id
            room:setPlayerMark(player, "wzzz__yiji-round", mark)
            return true
          end
          return false
        end, Player.HistoryRound)
      end
      return mark == dying_event.id
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, yiji.name)
    if player.dead or player:isKongcheng() or #room:getOtherPlayers(player, false) == 0 then return end
    room:askToYiji(player, {
      cards = player:getCardIds("h"),
      targets = room:getOtherPlayers(player, false),
      skill_name = yiji.name,
      min_num = 0,
      max_num = 1,
      prompt = "#wzzz__yiji-give:::1",
    })
  end,
})

return yiji
