
local ersheng = fk.CreateSkill {
  name = "ersheng",
}

Fk:loadTranslationTable{
  ["ersheng"] = "二圣",
  [":ersheng"] = "一号位不以此法获得牌时，你摸等量的牌；一号位回合结束时，你可以视为使用其本回合使用过的任意张不同名的基本牌和普通锦囊牌。",

  ["#ersheng-use"] = "二圣：你可以视为使用其中任意张牌",
}

ersheng:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(ersheng.name) then
      for _, move in ipairs(data) do
        if move.to and move.to.seat == 1 and move.toArea == Player.Hand and move.skillName ~= ersheng.name then
          return true
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local n = 0
    for _, move in ipairs(data) do
      if move.to and move.to.seat == 1 and move.toArea == Player.Hand and move.skillName ~= ersheng.name then
        n = n + #move.moveInfo
      end
    end
    player:drawCards(n, ersheng.name)
  end,
})

ersheng:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(ersheng.name) and target.seat == 1 and
      #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        local use = e.data
        return use.from == target and
          (use.card.type == Card.TypeBasic or use.card:isCommonTrick())
      end, Player.HistoryTurn) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local names = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      local use = e.data
      if use.from == target and (use.card.type == Card.TypeBasic or use.card:isCommonTrick()) then
        table.insertIfNeed(names, use.card.name)
      end
    end, Player.HistoryTurn)
    while not player.dead do
      local use = room:askToUseVirtualCard(player, {
        name = names,
        skill_name = ersheng.name,
        prompt = "#ersheng-use",
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
      if use then
        for i = #names, 1, -1 do
          if Fk:cloneCard(names[i]).trueName == use.card.trueName then
            table.remove(names, i)
          end
        end
      else
        return
      end
    end
  end,
})

return ersheng
