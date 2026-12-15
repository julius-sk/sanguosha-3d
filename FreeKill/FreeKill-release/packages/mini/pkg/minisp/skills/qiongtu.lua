local qiongtu = fk.CreateSkill {
  name = "mini__qiongtu",
}

Fk:loadTranslationTable{
  ["mini__qiongtu"] = "穷途",
  [":mini__qiongtu"] = "当你进入濒死状态时，若〖咏怀〗剩余分支数大于一，你可以移除其中一个分支，将体力值回复至1点，"..
  "然后令一名其他角色执行此分支的效果。",

  ["#mini__qiongtu-choice"] = "穷途：你可以移除一个“咏怀”分支，体力回复至1点，令一名其他角色执行分支效果",
  ["#mini__qiongtu-choose"] = "穷途：令一名其他角色%arg",

  ["$mini__qiongtu1"] = "欲行千里者，止于穷途；志怀八方者，空老林泉。",
  ["$mini__qiongtu2"] = "欲折吾志为糠秕，吾宁不涉此穷途！",
}

qiongtu:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(qiongtu.name) and
      player.hp < 1 and player:hasSkill("yonghuai", true) and #player:getTableMark("yonghuai") < 2
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    for i = 1, 3 do
      if not table.contains(player:getTableMark("yonghuai"), i) then
        table.insert(choices, "yonghuai"..i)
      end
    end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = qiongtu.name,
      prompt = "#mini__qiongtu-choice",
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = tonumber(choice[9]) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:addTableMark(player, "yonghuai", choice)
    room:recover{
      who = player,
      num = 1 - player.hp,
      recoverBy = player,
      skillName = qiongtu.name,
    }
    if player.dead or #room:getOtherPlayers(player, false) == 0 then return end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = qiongtu.name,
      prompt = "#mini__qiongtu-choose:::yonghuai"..choice,
      cancelable = false,
    })[1]
    if choice == 1 then
      room:setPlayerMark(to, "yonghuai-turn", 1)
      to:drawCards(2, "yonghuai")
    elseif choice == 2 then
      room:askToUseVirtualCard(to, {
        name = to:getViewAsCardNames("yonghuai", Fk:getAllCardNames("t")),
        skill_name = "yonghuai",
        prompt = "#yonghuai-use",
        cancelable = true,
      })
    elseif choice == 3 then
      local cards = room:getNCards(3)
      local card = room:askToChooseCards(to, {
        target = to,
        min = 1,
        max = 1,
        flag = { card_data = { { "Top", cards } } },
        skill_name = "yonghuai",
        prompt = "#yonghuai-prey",
      })
      room:moveCardTo(card, Player.Hand, to, fk.ReasonJustMove, "yonghuai", nil, false, to)
      if to.dead then return end
      cards = table.filter(cards, function (id)
        return table.contains(room.draw_pile, id)
      end)
      if #cards == 0 then return end
      room:askToGuanxing(to, {
        cards = cards,
        skill_name = "yonghuai",
      })
    end
  end,
})

return qiongtu
