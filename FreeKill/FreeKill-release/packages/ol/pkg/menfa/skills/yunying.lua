local yunying = fk.CreateSkill {
  name = "yunying",
  tags = { Skill.Compulsory },
  add_skills = { "#ThisTurnDiscardedRecorder" },
}

Fk:loadTranslationTable{
  ["yunying"] = "云影",
  [":yunying"] = "锁定技，每个结束阶段，上次〖遁迹〗目标角色每满足一项，你便执行一项："..
  "1.本回合扣减过体力，你将所有黑色手牌当无距离限制的【杀】使用；2.本回合失去过手牌，你将手牌摸至X张（X为本回合弃牌堆中黑色牌数且至多为5）。",

  ["@[yunying]"] = "云影",
  ["yunying_slash"] = "转化杀",
  ["#yunying-use"] = "云影：请将所有黑色手牌当无距离限制的【杀】使用",

  ["$yunying1"] = "晓角吟风，一叶坠露。",
  ["$yunying2"] = "鬓动云影，搅乱天星。",
}

yunying:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yunying.name) and target.phase == Player.Finish and
      (player:getMark("@[chara]dunji") ~= 0 and
      #player.room.logic:getEventsOfScope(GameEvent.ChangeHp, 1, function(e)
        return e.data.who.id == player:getMark("@[chara]dunji") and e.data.num < 0
      end, Player.HistoryTurn) > 0 or
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.from and move.from.id == player:getMark("@[chara]dunji") then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand then
                return true
              end
            end
          end
        end
      end, Player.HistoryTurn) > 0)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local who = room:getPlayerById(player:getMark("@[chara]dunji"))
    local choices = {}
    --提前决定可选的选项，可自选顺序，可空发，转化杀只能选择1个目标
    if #room.logic:getEventsOfScope(GameEvent.ChangeHp, 1, function(e)
      return e.data.who == who and e.data.num < 0
    end, Player.HistoryTurn) > 0 then
      table.insert(choices, "yunying_slash")
    end
    if #room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
      for _, move in ipairs(e.data) do
        if move.from == who then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end, Player.HistoryTurn) > 0 then
      table.insert(choices, "draw_card")
    end
    while #choices > 0 do
      local choice = (#choices > 1) and room:askToChoice(player, {
        choices = choices,
        skill_name = yunying.name,
      }) or choices[1]
      table.removeOne(choices, choice)
      if choice == "yunying_slash" then
        local cards = table.filter(player:getCardIds("h"), function(id)
          return Fk:getCardById(id).color == Card.Black
        end)
        if #cards > 0 then
          local slash = Fk:cloneCard("slash", nil, nil, yunying.name, cards)
          local tos = slash:getAvailableTargets(player, { bypass_distances = true, bypass_times = true })
          if #tos > 0 then
            tos = room:askToChoosePlayers(player, {
              targets = tos,
              min_num = 1,
              max_num = 1,
              prompt = "#yunying-use",
              skill_name = yunying.name,
              cancelable = false
            })
          end
          room:useCard {
            from = player,
            card = slash,
            tos = tos,
            extraUse = true,
          }
          if player.dead then return end
        end
      elseif choice == "draw_card" then
        local n = #table.filter(room:getBanner("ThisTurnDiscarded-turn") or {}, function(id)
          return Fk:getCardById(id).color == Card.Black
        end)
        n = math.min(n, 5) - player:getHandcardNum()
        if n > 0 then
          player:drawCards(n, yunying.name)
          if player.dead then return end
        end
      end
    end
  end,
})

yunying:addAcquireEffect(function(self, player)
  player.room:setPlayerMark(player, "@[yunying]", 1)
end)

yunying:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "@[yunying]", 0)
end)

Fk:addQmlMark{
  name = "yunying",
  how_to_show = function(name, value, p)
    local n = #table.filter(Fk:currentRoom():getBanner("ThisTurnDiscarded-turn") or {}, function(id)
      return Fk:getCardById(id).color == Card.Black
    end)
    if n > 0 then
      return tostring(n)
    end
    return "#hidden"
  end,
}

return yunying
