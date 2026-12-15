local shezang = fk.CreateSkill {
  name = "sxfy__shezang",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["sxfy__shezang"] = "奢葬",
  [":sxfy__shezang"] = "限定技，当你进入濒死状态时，你可以将场上至多四张牌移至你的装备区。",

  ["#sxfy__shezang-move"] = "奢葬：你可以选择一名其他角色，将其装备区里一张牌移至你的装备区（剩余%arg次）",
}

shezang:addEffect(fk.EnterDying, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(shezang.name) and
      player:usedSkillTimes(shezang.name, Player.HistoryGame) == 0 and
      #player.room:canMoveCardInBoard("e", player.room:getOtherPlayers(player, false), nil, { player }) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room

    local targets = table.filter(room.alive_players, function(p)
      return p ~= player and p:canMoveCardsInBoardTo(player, "e")
    end)
    if #targets == 0 then
      return false
    end

    local tos = room:askToChoosePlayers(
      player,
      {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = shezang.name,
        prompt = "#sxfy__shezang-move:::" .. 4,
        no_indicate = true,
      }
    )

    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = shezang.name
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:askToMoveCardInBoard(
      player,
      {
        target_one = to,
        target_two = player,
        flag = "e",
        skill_name = skillName,
        move_from = to,
      }
    )

    for i = 1, 3 do
      local targets = table.filter(room.alive_players, function(p)
        return p ~= player and p:canMoveCardsInBoardTo(player, "e")
      end)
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
          prompt = "#sxfy__shezang-move:::" .. 4 - i,
        }
      )

      if #tos == 0 then
        break
      end

      room:askToMoveCardInBoard(
        player,
        {
          target_one = tos[1],
          target_two = player,
          flag = "e",
          skill_name = skillName,
          move_from = tos[1],
        }
      )
    end
  end,
})

return shezang
