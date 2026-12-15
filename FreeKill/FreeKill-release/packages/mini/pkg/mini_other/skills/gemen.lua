
local gemen = fk.CreateSkill{
  name = "mini__gemen",
  max_branches_use_time = {
    ["draw"] = {
      [Player.HistoryTurn] = 1
    },
    ["give"] = {
      [Player.HistoryTurn] = 1
    },
  }
}

Fk:loadTranslationTable{
  ["mini__gemen"] = "哥们",
  [":mini__gemen"] = "每回合各限一次，当其他角色成为普通锦囊牌的唯一目标时，若你与其距离1以内，则你可以选择一项："..
  "1.你与其各摸一张牌，然后你也成为此牌目标；2.你与其依次交给使用者一张牌，然后取消之。",

  ["#mini__gemen-invoke"] = "哥们：%dest 成为%arg目标，你可以选择一项",
  ["mini__gemen_draw"] = "与%dest各摸一张牌，你也成为此牌目标",
  ["mini__gemen_give"] = "与%dest各交给%src一张牌，取消之",
  ["#mini__gemen-give"] = "哥们：请交给 %dest 一张牌",

  ["$mini__gemen1"] = "坚持表决，反对延后。",
  ["$mini__gemen2"] = "支持兔子，投票有我一份。",
}

gemen:addEffect(fk.TargetConfirming, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(gemen.name) and target ~= player and
      not data.cancelled and data.card:isCommonTrick() and data:isOnlyTarget(target) and
      player:compareDistance(target, 1, "<=") then
      if gemen:withinBranchTimesLimit(player, "draw", Player.HistoryTurn) then
        return true
      elseif gemen:withinBranchTimesLimit(player, "give", Player.HistoryTurn) then
        return not player:isNude() and not target:isNude() and not data.from.dead
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    if gemen:withinBranchTimesLimit(player, "draw", Player.HistoryTurn) then
      table.insert(choices, "mini__gemen_draw::"..data.to.id)
    end
    if gemen:withinBranchTimesLimit(player, "give", Player.HistoryTurn) then
      table.insert(choices, "mini__gemen_give:"..data.from.id..":"..data.to.id)
    end
    local choice = room:askToChoice(player, {
      skill_name = gemen.name,
      prompt = "#mini__gemen-invoke::"..data.to.id..":"..data.card:toLogString(),
      choices = choices,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice:startsWith("mini__gemen_draw") then
      player:addSkillBranchUseHistory(gemen.name, "draw", 1)
      player:drawCards(1, gemen.name)
      if not target.dead then
        target:drawCards(1, gemen.name)
      end
      if data.from ~= player then
        data:addTarget(player)
      end
    else
      player:addSkillBranchUseHistory(gemen.name, "give", 1)
      if data.from ~= player then
        local card = room:askToCards(player, {
          skill_name = gemen.name,
          min_num = 1,
          max_num = 1,
          prompt = "#mini__gemen-give::"..data.from.id,
          include_equip = true,
          cancelable = false,
        })
        room:moveCardTo(card, Card.PlayerHand, data.from, fk.ReasonGive, gemen.name, nil, true, player)
      end
      if not target:isNude() and not data.from.dead then
        local card = room:askToCards(target, {
          skill_name = gemen.name,
          min_num = 1,
          max_num = 1,
          prompt = "#mini__gemen-give::"..data.from.id,
          include_equip = true,
          cancelable = false,
        })
        room:moveCardTo(card, Card.PlayerHand, data.from, fk.ReasonGive, gemen.name, nil, true, target)
      end
      data:cancelCurrentTarget()
    end
  end,
})

return gemen
