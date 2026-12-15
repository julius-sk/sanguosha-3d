-- General: 族陆郁生 (tj250__zuluyusheng) / Skill: 泽烈
-- adapted from ol/pkg/menfa/skills/zelie.lua
local zelie = fk.CreateSkill {
  name = "tj250__zelie",
  tags = { Skill.Family },
}

Fk:loadTranslationTable{
  ["tj250__zelie"] = "泽烈",
  [":tj250__zelie"] = "宗族技，当同族角色失去其场上的所有牌后，你可以令一名角色本回合下一次摸/弃置牌后，再摸/弃置一张牌。",

  ["tj250__zelie_active"] = "泽烈",
  ["#tj250__zelie-choose"] = "泽烈：你可以令一名角色本回合下次摸牌再摸一张牌/弃牌后再弃一张牌",
  ["tj250__zelie_draw"] = "摸牌后再摸一张牌",
  ["tj250__zelie_discard"] = "弃牌后再弃一张牌",
  ["@tj250__zelie_draw-turn"] = "泽烈 摸牌",
  ["@tj250__zelie_discard-turn"] = "泽烈 弃牌",
}

-- Family check without the utility package: two generals are of the same family when both
-- displayed names start with "族" and the next character (the surname) is equal.
local function sameFamily(player, target)
  if player == target then return true end
  local function surnames(p)
    local ret = {}
    for _, g in ipairs({ p.general, p.deputyGeneral }) do
      if g and g ~= "" then
        local name = Fk:translate(g, "zh_CN")
        if string.sub(name, 1, 3) == "族" and #name >= 6 then
          table.insert(ret, string.sub(name, 4, 6))
        end
      end
    end
    return ret
  end
  local a, b = surnames(player), surnames(target)
  return table.find(a, function (s) return table.contains(b, s) end) ~= nil
end

zelie:addAuxActiveSkill("tj250__zelie_active", {
  interaction = UI.OptionBox { options = { "tj250__zelie_draw", "tj250__zelie_discard" }, direct_send = true },
  card_num = 0,
  target_num = 1,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0
  end,
})

zelie:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  trigger_times = function(self, event, target, player, data)
    local tos = {}
    if player:hasSkill(zelie.name) then
      for _, move in ipairs(data) do
        if move.from and sameFamily(player, move.from) and #move.from:getCardIds("ej") == 0 then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerEquip or info.fromArea == Card.PlayerJudge then
              table.insertIfNeed(tos, move.from)
            end
          end
        end
      end
    end
    return #tos
  end,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zelie.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "tj250__zelie_active",
      prompt = "#tj250__zelie-choose",
      cancelable = true,
    })
    if success and dat then
      event:setCostData(self, {tos = dat.targets, choice = dat.interaction})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice
    room:addPlayerMark(to, "@"..choice.."-turn", 1)
  end,
})

zelie:addEffect(fk.AfterCardsMove, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    if player:getMark("@tj250__zelie_draw-turn") > 0 then
      for _, move in ipairs(data) do
        if move.to == player and move.moveReason == fk.ReasonDraw then
          return true
        end
      end
    end
    if player:getMark("@tj250__zelie_discard-turn") > 0 then
      for _, move in ipairs(data) do
        if move.from == player and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choices = {}
    for _, move in ipairs(data) do
      if move.to == player and move.moveReason == fk.ReasonDraw then
        table.insertIfNeed(choices, "draw")
      end
      if move.from == player and move.moveReason == fk.ReasonDiscard then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
            table.insertIfNeed(choices, "discard")
          end
        end
      end
    end
    if player:getMark("@tj250__zelie_draw-turn") > 0 and table.contains(choices, "draw") then
      local n = player:getMark("@tj250__zelie_draw-turn")
      room:setPlayerMark(player, "@tj250__zelie_draw-turn", 0)
      player:drawCards(n, zelie.name)
      if player.dead then return end
    end
    if player:getMark("@tj250__zelie_discard-turn") > 0 and table.contains(choices, "discard") then
      local n = player:getMark("@tj250__zelie_discard-turn")
      room:setPlayerMark(player, "@tj250__zelie_discard-turn", 0)
      room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = zelie.name,
        cancelable = false,
      })
    end
  end,
})

-- AI: extra draw for yourself
zelie:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "AskForUseActiveSkill" or ai.data[1] ~= "tj250__zelie_active" then return nil end
    return { {}, { ai.player }, "tj250__zelie_draw" }, 1
  end,
})

return zelie
