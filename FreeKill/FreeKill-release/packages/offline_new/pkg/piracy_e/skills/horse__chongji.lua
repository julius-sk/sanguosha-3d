local chongji = fk.CreateSkill {
  name = "horse__chongji",
}

Fk:loadTranslationTable{
  ["horse__chongji"] = "冲迹",
  [":horse__chongji"] = "当你使用单目标伤害牌时，你可以消耗1点速度，令此牌额外结算一次；"..
  "当你回复体力后，你可以消耗1点速度，令一名交给过你牌的角色回复等量的体力并摸一张牌。",

  ["#horse__chongji-invoke"] = "冲迹：消耗1点速度，令此%arg额外结算一次",
  ["#horse__chongji-choose"] = "冲迹：消耗1点速度，令一名角色回复%arg点体力并摸一张牌",
}

chongji:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chongji.name) and
      data.card.is_damage_card and #data.tos == 1 and player:getMark("@ofl_speed") > 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = chongji.name,
      prompt = "#horse__chongji-invoke:::"..data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:removePlayerMark(player, "@ofl_speed", 1)
    data.additionalEffect = (data.additionalEffect or 0) + 1
  end,
})

chongji:addEffect(fk.HpRecover, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chongji.name) and
      player:getMark("@ofl_speed") > 0 and
      table.find(player:getTableMark(chongji.name), function(p)
        return not p.dead
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = player:getTableMark(chongji.name),
      skill_name = chongji.name,
      prompt = "#horse__chongji-choose:::"..data.num,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@ofl_speed", 1)
    local to = event:getCostData(self).tos[1]
    room:recover{
      who = to,
      num = data.num,
      recoverBy = player,
      skillName = chongji.name,
    }
    if not to.dead then
      to:drawCards(1, chongji.name)
    end
  end,
})

chongji:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player:hasSkill(chongji.name, true) then
      for _, move in ipairs(data) do
        if move.proposer and move.to == player and move.moveReason == fk.ReasonGive then
          return true
        end
      end
    end
  end,
  on_refresh = function (self, event, target, player, data)
    for _, move in ipairs(data) do
      if move.proposer and move.to == player and move.moveReason == fk.ReasonGive then
        player.room:addTableMarkIfNeed(player, chongji.name, move.proposer)
      end
    end
  end,
})

chongji:addAcquireEffect(function (self, player, is_start)
  local room = player.room
  local mark = {}
  room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
    for _, move in ipairs(e) do
      if move.proposer and move.to == player and move.moveReason == fk.ReasonGive then
        table.insertIfNeed(mark, move.proposer)
        if #mark == #room.players then
          return true
        end
      end
    end
  end, Player.HistoryGame)
  room:setPlayerMark(player, chongji.name, mark)
end)

return chongji
