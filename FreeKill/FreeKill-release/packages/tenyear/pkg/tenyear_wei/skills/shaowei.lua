local shaowei = fk.CreateSkill{
  name = "shaowei",
}

Fk:loadTranslationTable{
  ["shaowei"] = "绍威",
  [":shaowei"] = "每回合限一次，你失去<font color='red'>♦</font>牌后，你可以摸两张牌；"..
  "你失去<font color='red'>♥</font>牌后，你可以回复1点体力并恢复一个装备栏。",

  ["#shaowei-invoke"] = "绍威：你可以选择一项",
  ["shaowei_recover"] = "回复1点体力并恢复一个装备栏",
  ["#shaowei-resume"] = "绍威：恢复一个装备栏",

  ["$shaowei1"] = "打得平兴索，拳下不饶人！",
  ["$shaowei2"] = "咳咳，这天下英雄，唯我关氏父女尔！",
}

shaowei:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shaowei.name) and player:usedSkillTimes(shaowei.name, Player.HistoryTurn) == 0 then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              if info.beforeCard.suit == Card.Diamond or info.beforeCard.suit == Card.Heart then
                return true
              end
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
            if info.beforeCard.suit == Card.Diamond then
              table.insertIfNeed(choices, "draw2")
            elseif info.beforeCard.suit == Card.Heart then
              table.insertIfNeed(choices, "shaowei_recover")
            end
          end
          if #choices == 2 then break end
        end
      end
    end
    local choice = room:askToChoice(player, {
      skill_name = shaowei.name,
      choices = choices,
      prompt = "#shaowei-invoke",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if event:getCostData(self).choice == "draw2" then
      player:drawCards(2, shaowei.name)
    else
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = shaowei.name,
      }
      if player.dead then return end
      local slots = table.filter(player.sealedSlots, function(slot)
        return slot ~= Player.JudgeSlot and slot ~= Player.HandSlot
      end)
      if #slots > 0 then
        local choice = room:askToChoice(player, {
          choices = slots,
          skill_name = shaowei.name,
          prompt = "#shaowei-resume",
        })
        room:resumePlayerArea(player, choice)
      end
    end
  end,
})

return shaowei
