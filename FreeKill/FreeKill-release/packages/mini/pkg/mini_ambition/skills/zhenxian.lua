local zhenxian = fk.CreateSkill {
  name = "zhenxian",
}

Fk:loadTranslationTable{
  ["zhenxian"] = "镇舷",
  [":zhenxian"] = "出牌阶段限三次，你可以重铸一张牌（不能是本阶段你以此法重铸过的点数）。若此牌点数与你本回合上次重铸的牌的点数相邻，"..
  "你可以将其他角色场上的一张牌移动至你对应区域内，或令此技能本阶段发动次数+1。",

  ["#zhenxian"] = "镇舷：你可以重铸一张牌，若与上次重铸牌点数相邻，获得额外效果",
  ["zhenxian_move"] = "将其他角色场上一张牌移动至你场上",
  ["zhenxian_times"] = "“镇舷”本阶段发动次数+1",
  ["#zhenxian-choose"] = "镇舷：将其他角色场上的一张牌移动至你对应区域内",

  ["$zhenxian1"] = "但有继业之志，何患身侧无人？",
  ["$zhenxian2"] = "欲承父兄壮志，还请卿等鼎力助之。",
}

zhenxian:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#zhenxian",
  card_num = 1,
  target_num = 0,
  times = function(self, player)
    return player.phase == Player.Play and
      3 + player:getMark("zhenxian-phase") - player:usedSkillTimes(zhenxian.name, Player.HistoryPhase) or -1
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(zhenxian.name, Player.HistoryPhase) < 3 + player:getMark("zhenxian-phase")
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not table.contains(player:getTableMark("zhenxian_nums-phase"), Fk:getCardById(to_select).number)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local last_num = 0
    local event = room.logic:getEventsByRule(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.from == player then
          if move.moveReason == fk.ReasonRecast then
            for _, info in ipairs(move.moveInfo) do
              last_num = last_num + Fk:getCardById(info.cardId).number
            end
            return true
          end
        end
      end
    end, nil, Player.HistoryTurn)
    local number = Fk:getCardById(effect.cards[1]).number
    room:addTableMark(player, "zhenxian_nums-phase", number)
    room:recastCard(effect.cards, player, zhenxian.name)
    if player.dead then return end
    if #event == 1 and math.abs(number - last_num) == 1 then
      local targets = table.filter(room:getOtherPlayers(player, false), function (p)
        return p:canMoveCardsInBoardTo(player, "e")
      end)
      local all_choices = { "zhenxian_move", "zhenxian_times", "Cancel" }
      local choices = table.simpleClone(all_choices)
      if #targets == 0 then
        table.remove(choices, 1)
      end
      local choice = room:askToChoice(player, {
        choices = choices,
        skill_name = zhenxian.name,
        all_choices = all_choices,
      })
      if choice == "zhenxian_move" then
        local to = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = 1,
          prompt = "#zhenxian-choose",
          skill_name = zhenxian.name,
          cancelable = true,
        })
        if #to > 0 then
          to = to[1]
          room:askToMoveCardInBoard(player, {
            target_one = to,
            target_two = player,
            skill_name = zhenxian.name,
            move_from = to,
          })
        end
      elseif choice == "zhenxian_times" then
        room:addPlayerMark(player, "zhenxian-phase", 1)
      end
    end
  end,
})

return zhenxian
