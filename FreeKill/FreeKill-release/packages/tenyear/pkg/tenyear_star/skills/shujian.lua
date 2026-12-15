
local shujian = fk.CreateSkill {
  name = "shujian",
  max_branches_use_time = {
    ["shujian_card"] = {
      [Player.HistoryRound] = 1
    },
    ["shujian_slash"] = {
      [Player.HistoryRound] = 1
    },
    ["shujian_losehp"] = {
      [Player.HistoryRound] = 1
    },
  },
}

Fk:loadTranslationTable{
  ["shujian"] = "数谏",
  [":shujian"] = "每轮每项限一次，每名角色的回合开始时，你可以选择一项令其执行："..
  "1.获得一张多目标牌；2.下个出牌阶段可使用【杀】次数+1；3.令一名角色失去1点体力。",

  ["#shujian-invoke"] = "数谏：你可以选择一项令 %dest 执行",
  ["shujian_card"] = "获得一张多目标牌",
  ["shujian_slash"] = "使用【杀】次数+1",
  ["shujian_losehp"] = "令一名角色失去1点体力",
  ["#shujian-choose"] = "数谏：令一名角色失去1点体力",

  ["$shujian1"] = "",
  ["$shujian2"] = "",
}

shujian:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shujian.name) and not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local all_choices = { "shujian_card", "shujian_slash", "shujian_losehp" }
    local choices = table.filter(all_choices, function (choice)
      return shujian:withinBranchTimesLimit(player, choice, Player.HistoryRound)
    end)
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = shujian.name,
      prompt = "#shujian-invoke::" .. target.id,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { target }, history_branch = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).history_branch
    room:addTableMarkIfNeed(player, "qiandu", choice)
    if choice == "shujian_card" then
      for _, id in ipairs(table.reverse(room.draw_pile)) do
        if Fk:getCardById(id).multiple_targets then
          room:moveCardTo(id, Card.PlayerHand, target, fk.ReasonJustMove, shujian.name, nil, false, target)
          return
        end
      end
    elseif choice == "shujian_slash" then
      room:addPlayerMark(target, "shujian_slash", 1)
    else
      local to = room:askToChoosePlayers(target, {
        min_num = 1,
        max_num = 1,
        targets = room:getAlivePlayers(false),
        skill_name = shujian.name,
        prompt = "#shujian-choose",
        cancelable = false,
      })[1]
      room:loseHp(to, 1, shujian.name, target)
    end
  end,
})

shujian:addEffect(fk.EventPhaseStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player.phase == Player.Play and player:getMark("shujian_slash") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, MarkEnum.SlashResidue.."-phase", player:getMark("shujian_slash"))
    room:setPlayerMark(player, "shujian_slash", 0)
  end,
})

return shujian
