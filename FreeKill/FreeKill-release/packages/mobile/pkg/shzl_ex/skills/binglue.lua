
local binglue = fk.CreateSkill {
  name = "mobile__binglue",
}

Fk:loadTranslationTable{
  ["mobile__binglue"] = "兵略",
  [":mobile__binglue"] = "你一次性弃置恰好X张牌名相同的牌后（X为你的体力值），可以对一名其他角色造成1点伤害。",

  ["#mobile__binglue-choose"] = "兵略：你可以对一名其他角色造成1点伤害",

  ["$mobile__binglue1"] = "敌计有尽，吾略无穷！",
  ["$mobile__binglue2"] = "常闻史书汉典，开智以增谋算！",
}

binglue:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(binglue.name) and
      player.hp > 0 and #player.room:getOtherPlayers(player, false) > 0 then
      local n, name = 0, ""
      for _, move in ipairs(data) do
        if move.from == player and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              if name == "" then
                name = info.beforeCard.trueName
                n = n + 1
              else
                if name == info.beforeCard.trueName then
                  n = n + 1
                else
                  return false
                end
              end
            end
          end
        end
      end
      return n == player.hp
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#mobile__binglue-choose",
      skill_name = binglue.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:damage{
      from = player,
      to = event:getCostData(self).tos[1],
      damage = 1,
      skillName = binglue.name,
    }
  end,
})

local AI = Fk.Ltk.AI
binglue:addAI(AI.reuse("juece", AI.InvokeStrategy))

return binglue
