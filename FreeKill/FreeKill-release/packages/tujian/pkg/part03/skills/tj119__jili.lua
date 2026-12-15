-- General: tj119__shamoke (沙摩柯)  Skill: 蒺藜
-- adapted from tenyear/pkg/tenyear_huicui/skills/jilis.lua

local tj119__jili = fk.CreateSkill{
  name = "tj119__jili",
}

Fk:loadTranslationTable{
  ["tj119__jili"] = "蒺藜",
  ["#tj119__jili-discard"] = "蒺藜：你可以弃置一张牌，然后摸一张牌",
  [":tj119__jili"] = "当你于一回合内使用或打出第X张牌时，你可以摸X张牌（X为你的攻击范围）。回合结束时，你可以弃一张牌然后摸一张牌。",
}

local spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj119__jili.name) then
      local x, y = player:getAttackRange(), player:getMark("tj119__jili_times-turn")
      if x >= y then
        local room = player.room
        y = #room.logic:getEventsByRule(GameEvent.UseCard, x + 1, function (e)
          return e.data.from == player
        end, nil, Player.HistoryTurn) +
        #room.logic:getEventsByRule(GameEvent.RespondCard, x + 1, function (e)
          return e.data.from == player
        end, nil, Player.HistoryTurn)
        room:setPlayerMark(player, "tj119__jili_times-turn", y)
        return x == y
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(player:getAttackRange(), tj119__jili.name)
  end,
}
tj119__jili:addEffect(fk.CardUsing, spec)
tj119__jili:addEffect(fk.CardResponding, spec)


tj119__jili:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj119__jili.name) and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = tj119__jili.name,
      prompt = "#tj119__jili-discard",
      cancelable = true,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, tj119__jili.name, player, player)
    if not player.dead then
      player:drawCards(1, tj119__jili.name)
    end
  end,
})

return tj119__jili
