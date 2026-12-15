local zhiyin = fk.CreateSkill {
  name = "horse__zhiyin",
}

Fk:loadTranslationTable{
  ["horse__zhiyin"] = "知音",
  [":horse__zhiyin"] = "每个准备阶段，你可以消耗1点速度，然后声明任意种花色。回合结束时，每有一种花色的牌被使用过，你与当前回合角色各摸一张牌；"..
  "每有一种花色的牌未被使用，你失去1点体力。",

  ["#horse__zhiyin-invoke"] = "知音：消耗1点速度，选择任意种花色，回合结束时根据此花色牌是否被使用执行效果",
  ["@[suits]horse__zhiyin-turn"] = "知音",
}

local suits = { "log_spade", "log_club", "log_heart", "log_diamond" }

zhiyin:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhiyin.name) and target.phase == Player.Start and
      player:getMark("@ofl_speed") > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = room:askToChoices(player, {
      choices = suits,
      min_num = 1,
      max_num = 4,
      skill_name = zhiyin.name,
      prompt = "#horse__zhiyin-invoke",
      cancelable = true,
    })
    if #choices > 0 then
      event:setCostData(self, { choices = choices })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@ofl_speed", 1)
    local choices = event:getCostData(self).choices
    for i = 1, 4 do
      if table.contains(choices, suits[i]) then
        room:addTableMarkIfNeed(player, "@[suits]horse__zhiyin-turn", i)
      end
    end
  end,
})

zhiyin:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return player:getMark("@[suits]horse__zhiyin-turn") ~= 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark("@[suits]horse__zhiyin-turn")
    local n = 0
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      if table.removeOne(mark, e.data.card.suit) then
        n = n + 1
      end
    end, Player.HistoryTurn)
    if n > 0 then
      player:drawCards(n, zhiyin.name)
      if not target.dead then
        target:drawCards(n, zhiyin.name)
      end
    end
    if #mark > 0 and not player.dead then
      room:loseHp(player, #mark, zhiyin.name, player)
    end
  end,
})

return zhiyin
