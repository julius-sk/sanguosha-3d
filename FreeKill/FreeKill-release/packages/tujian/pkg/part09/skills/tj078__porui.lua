-- General: 乐綝 (tj078__lechen) / Skill: 破锐
-- adapted from tenyear/pkg/tenyear_huicui/skills/porui.lua
local porui = fk.CreateSkill {
  name = "tj078__porui",
  dynamic_desc = function(self, player)
    local str = "tj078__porui_inner:"..(player:getMark("tj078__gonghu1") + 1)..":"
    if player:getMark("tj078__gonghu2") == 0 then
      str = str.."tj078__porui_give"
    end
    return str
  end,
}

Fk:loadTranslationTable{
  ["tj078__porui"] = "破锐",
  [":tj078__porui"] = "每轮限一次，其他角色的结束阶段，你可以弃置一张牌并选择一名此回合内失去过牌的另一名其他角色，你视为对该角色依次使用X+1张【杀】，然后你交给其X张手牌（X为其失去的牌数且最多为5，手牌不足X张则全给）。",

  [":tj078__porui_inner"] = "每轮限{1}次，其他角色的结束阶段，你可以弃置一张牌并选择本回合失去过牌的另一名其他角色，"..
  "视为对该角色依次使用X+1张【杀】{2}。（X为其本回合失去的牌数且最多为5）",
  ["tj078__porui_give"] = "，然后你交给其X张手牌",

  ["#tj078__porui-choose"] = "破锐：弃置一张牌，视为对一名角色使用其失去牌数+1张【杀】",
  ["#tj078__porui_tip"] = "失去牌数 %arg",
  ["#tj078__porui-give"] = "破锐：交给 %dest %arg张手牌",

}

porui:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  times = function(self, player)
    return 1 + player:getMark("tj078__gonghu1") - player:usedSkillTimes(porui.name, Player.HistoryRound)
  end,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(porui.name) and target.phase == Player.Finish and target ~= player and
      not player:isNude() and player:usedSkillTimes(porui.name, Player.HistoryRound) < (player:getMark("tj078__gonghu1") == 0 and 1 or 2) then
      local room = player.room
      return #room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.from and move.from ~= player and move.from ~= target and not move.from.dead and
            (move.to ~= move.from or (move.toArea ~= Card.PlayerHand and move.toArea ~= Card.PlayerEquip)) then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                return true
              end
            end
          end
        end
      end, Player.HistoryTurn) > 0
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local num_map = {}
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.from and move.from ~= player and move.from ~= target and not move.from.dead and
          (move.to ~= move.from or (move.toArea ~= Card.PlayerHand and move.toArea ~= Card.PlayerEquip)) then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              num_map[tostring(move.from.id)] = num_map[tostring(move.from.id)] or 0
              num_map[tostring(move.from.id)] = math.min(5, num_map[tostring(move.from.id)] + 1)
            end
          end
        end
      end
    end, Player.HistoryTurn)
    local targets = table.filter(room.alive_players, function (p)
      return num_map[tostring(p.id)]
    end)
    local to, card = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = porui.name,
      prompt = "#tj078__porui-choose",
      cancelable = true,
      will_throw = true,
      target_tip_name = porui.name,
      extra_data = num_map,
    })
    if #to > 0 and #card > 0 then
      event:setCostData(self, {tos = to, cards = card, choice = num_map[tostring(to[1].id)]})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local give = player:getMark("tj078__gonghu2") == 0
    local to = event:getCostData(self).tos[1]
    local x = event:getCostData(self).choice
    room:throwCard(event:getCostData(self).cards, porui.name, player, player)
    for _ = 1, x + 1, 1 do
      if player.dead or to.dead or not room:useVirtualCard("slash", nil, player, to, porui.name, true) then break end
    end
    if give and not (player.dead or player:isKongcheng() or to.dead) then
      local cards = player:getCardIds("h")
      if #cards > x then
        cards = room:askToCards(player, {
          min_num = x,
          max_num = x,
          include_equip = false,
          skill_name = porui.name,
          cancelable = false,
          prompt = "#tj078__porui-give::"..to.id..":"..x,
        })
      end
      room:moveCardTo(cards, Player.Hand, to, fk.ReasonGive, porui.name, nil, false, player)
    end
  end,
})

-- AI: discard my least valuable card and hit the enemy who takes the most 【杀】 (X+1), lowest hp first on ties
local function poruiPlan(ai)
  if ai.mem.tj078__porui ~= nil then return ai.mem.tj078__porui end
  local plan = false
  local cards = ai:getEnabledCards()
  if #cards > 0 then
    ai:sortCards(cards, "keep_value")
    local num_map = (ai.data[4] or {}).extra_data or {}
    local best, best_v = nil, -1
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local v = (num_map[tostring(p.id)] or 1) * 10 - p.hp
        if v > best_v then best, best_v = p, v end
      end
    end
    if best then plan = { best, cards[1] } end
  end
  ai.mem.tj078__porui = plan
  return plan
end
porui:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = poruiPlan(ai)
    if not plan then return nil, 0 end
    return { plan[2] }, 1
  end,
  choose_players = function(self, ai)
    local plan = poruiPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})
-- AI: the X cards handed over afterwards are my least valuable ones
porui:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, ai.data[4].min_num + 1), 0
  end,
})

Fk:addTargetTip{
  name = "tj078__porui",
  target_tip = function(self, player, to_select, selected, selected_cards, card, selectable, extra_data)
    local porui_num = extra_data.extra_data[tostring(to_select.id)]
    if porui_num then
      return "#tj078__porui_tip:::"..porui_num
    end
  end,
}

return porui
