-- General: tj138__weiguanyinping (威关银屏)  Skill: 绍威
-- adapted from tenyear/pkg/tenyear_wei/skills/shaowei.lua

local tj138__shaowei = fk.CreateSkill{
  name = "tj138__shaowei",
}

Fk:loadTranslationTable{
  ["tj138__shaowei"] = "绍威",
  [":tj138__shaowei"] = "每回合限一次，当你失去♦牌后，你可以摸两张牌；当你失去♥牌后，你可以回复1点体力并恢复一个装备栏。",

  ["#tj138__shaowei-invoke"] = "绍威：你可以选择一项",
  ["tj138__shaowei_recover"] = "回复1点体力并恢复一个装备栏",
  ["#tj138__shaowei-resume"] = "绍威：恢复一个装备栏",
}

tj138__shaowei:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj138__shaowei.name) and player:usedSkillTimes(tj138__shaowei.name, Player.HistoryTurn) == 0 then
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
              table.insertIfNeed(choices, "tj138__shaowei_recover")
            end
          end
          if #choices == 2 then break end
        end
      end
    end
    local choice = room:askToChoice(player, {
      skill_name = tj138__shaowei.name,
      choices = choices,
      prompt = "#tj138__shaowei-invoke",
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
      player:drawCards(2, tj138__shaowei.name)
    else
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = tj138__shaowei.name,
      }
      if player.dead then return end
      local slots = table.filter(player.sealedSlots, function(slot)
        return slot ~= Player.JudgeSlot and slot ~= Player.HandSlot
      end)
      if #slots > 0 then
        local choice = room:askToChoice(player, {
          choices = slots,
          skill_name = tj138__shaowei.name,
          prompt = "#tj138__shaowei-resume",
        })
        room:resumePlayerArea(player, choice)
      end
    end
  end,
})

-- AI：受伤时优先回复（有被废除的装备栏也选回复），否则摸两张；满体力且只有回复可选时留着本回合次数。
tj138__shaowei:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, p = ai.data[1], ai.player
    local can_draw = table.contains(choices, "draw2")
    if table.contains(choices, "tj138__shaowei_recover") then
      local sealed = table.find(p.sealedSlots, function(s)
        return s ~= Player.JudgeSlot and s ~= Player.HandSlot
      end)
      if (p:isWounded() and (p.hp <= 2 or not can_draw)) or (sealed and not can_draw) then
        return { "tj138__shaowei_recover" }, 1
      end
    end
    if can_draw then return { "draw2" }, 1 end
    if table.contains(choices, "Cancel") then return { "Cancel" }, 0 end
    return { choices[1] }, 0 -- 恢复装备栏的询问
  end,
})

return tj138__shaowei
