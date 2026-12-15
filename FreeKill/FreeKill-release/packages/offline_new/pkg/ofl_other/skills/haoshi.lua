local haoshi = fk.CreateSkill {
  name = "ofl_ex__haoshi",
}

Fk:loadTranslationTable{
  ["ofl_ex__haoshi"] = "好施",
  [":ofl_ex__haoshi"] = "摸牌阶段，你可以多摸两张牌，然后手牌数唯一最多的角色将其一半手牌（向下取整）交给一名由你指定的手牌数最少的角色。",

  ["#ofl_ex__haoshi-choose"] = "好施：请选择%src将要交给牌的角色",
  ["#ofl_ex__haoshi-give"] = "好施：将%arg张手牌交给手牌%dest",
}

haoshi:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    data.n = data.n + 2
  end,
})

haoshi:addEffect(fk.AfterDrawNCards, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    local room = player.room

    if not (player:isAlive() and player:usedSkillTimes(haoshi.name, Player.HistoryPhase) > 0 and #room.alive_players > 1) then
      return false
    end

    local richers = {}
    for _, p in ipairs(room.alive_players) do
      if #richers == 0 then
        table.insert(richers, p)
      elseif p:getHandcardNum() > richers[1]:getHandcardNum() then
        richers = { p }
      elseif p:getHandcardNum() == richers[1]:getHandcardNum() then
        table.insert(richers, p)
      end
    end

    if #richers == 1 then
      event:setCostData(self, { richer = richers[1] })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = haoshi.name
    local room = player.room
    local richer = event:getCostData(self).richer

    local targets = {}
    for _, p in ipairs(room.alive_players) do
      if #targets == 0 then
        table.insert(targets, p)
      elseif p:getHandcardNum() < targets[1]:getHandcardNum() then
        targets = { p }
      elseif p:getHandcardNum() == targets[1]:getHandcardNum() then
        table.insert(targets, p)
      end
    end

    table.removeOne(targets, richer)

    if #targets == 0 then
      return false
    end

    local tos = room:askToChoosePlayers(
      player,
      {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = skillName,
        cancelable = false,
        prompt = "#ofl_ex__haoshi-choose:" .. richer.id,
      }
    )

    local halfHand = richer:getHandcardNum() // 2
    if halfHand < 1 then
      return false
    end

    local ids = room:askToCards(
      richer,
      {
        min_num = halfHand,
        max_num = halfHand,
        targets = tos,
        pattern = ".|.|.|hand",
        skill_name = skillName,
        prompt = "#ofl_ex__haoshi-give::" .. tos[1].id .. ":" .. halfHand,
        cancelable = false,
      }
    )
    room:moveCardTo(ids, Card.PlayerHand, tos[1], fk.ReasonGive, skillName, nil, false, richer)
  end,
})

return haoshi
