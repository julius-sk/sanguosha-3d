-- General: 周宣 (tj061__zhouxuan)
-- Skill: 占梦 (tj061__zhanmeng)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhanmeng.lua

local tj061__zhanmeng = fk.CreateSkill {
  name = "tj061__zhanmeng",
}

Fk:loadTranslationTable {
  ["tj061__zhanmeng"] = "占梦",
  [":tj061__zhanmeng"] = "每回合每项限一次，当你使用牌时，你可以选择一项：1.若上个回合内没有与之牌名相同的牌被使用过，你随机获得一张非伤害牌；2.当下个回合内与之牌名相同的牌第一次被使用后，你随机获得一张伤害牌；3.令一名其他角色弃置两张牌，若弃置牌的点数之和大于10，其受到1点火焰伤害。",

  ["zhanmeng1"] = "获得一张非伤害牌",
  ["zhanmeng2"] = "下回合内，当同名牌首次被使用后，你获得一张伤害牌",
  ["zhanmeng3"] = "令一名角色弃两张牌，若点数之和大于10，对其造成1点火焰伤害",
  ["#tj061__zhanmeng-choose"] = "占梦: 令一名角色弃置两张牌，若点数之和大于10，对其造成1点火焰伤害",
  ["#tj061__zhanmeng-discard"] = "占梦：弃置两张牌，若点数之和大于10，%src 对你造成1点火焰伤害",
  ["@tj061__zhanmeng_delay"] = "占梦",
  ["@tj061__zhanmeng_delay-turn"] = "占梦",

}

tj061__zhanmeng:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj061__zhanmeng.name) then
      local room = player.room
      local choices = {}
      if player:getMark("zhanmeng1-turn") == 0 then
        local yes = false
        local turn_events = room.logic:getEventsByRule(GameEvent.Turn, 1, function (e)
          return e ~= room.logic:getCurrentEvent():findParent(GameEvent.Turn)
        end, nil, Player.HistoryGame)
        if #turn_events > 0 then
          turn_events[1]:searchEvents(GameEvent.UseCard, 1, function (e)
            if e.data.card.trueName == data.card.trueName then
              yes = true
              return true
            end
          end)
        end
        if not yes then
          table.insert(choices, "zhanmeng1")
        end
      end
      if player:getMark("zhanmeng2-turn") == 0 then
        table.insert(choices, "zhanmeng2")
      end
      if player:getMark("zhanmeng3-turn") == 0 and
        table.find(room:getOtherPlayers(player, false), function (p)
          return not p:isNude()
        end) then
        table.insert(choices, "zhanmeng3")
      end
      if #choices > 0 then
        event:setCostData(self, {extra_data = choices})
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = event:getCostData(self).extra_data
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tj061__zhanmeng.name,
      all_choices = {"zhanmeng1", "zhanmeng2", "zhanmeng3", "Cancel"}
    })
    if choice ~= "Cancel" then
      if choice == "zhanmeng3" then
        local targets = table.filter(room:getOtherPlayers(player, false), function (p)
          return not p:isNude()
        end)
        local to = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = 1,
          prompt = "#tj061__zhanmeng-choose",
          skill_name = tj061__zhanmeng.name,
          cancelable = true,
        })
        if #to > 0 then
          event:setCostData(self, {tos = to, choice = choice})
          return true
        else
          return
        end
      else
        event:setCostData(self, {choice = choice})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:setPlayerMark(player, choice.."-turn", 1)
    if choice == "zhanmeng1" then
      local cards = {}
      for i = #room.draw_pile, 1, -1 do
        local id = room.draw_pile[i]
        if not Fk:getCardById(id).is_damage_card then
          table.insert(cards, id)
          break
        end
      end
      if #cards > 0 then
        room:moveCards({
          ids = cards,
          to = player,
          toArea = Card.PlayerHand,
          moveReason = fk.ReasonJustMove,
          proposer = player,
          skillName = tj061__zhanmeng.name,
        })
      end
    elseif choice == "zhanmeng2" then
      room:setPlayerMark(player, "@tj061__zhanmeng_delay", data.card.trueName)
    elseif choice == "zhanmeng3" then
      local to = event:getCostData(self).tos[1]
      local cards = room:askToDiscard(to, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = tj061__zhanmeng.name,
        cancelable = false,
        prompt = "#tj061__zhanmeng-discard:"..player.id,
      })
      if #cards > 0 then
        local n = 0
        for _, id in ipairs(cards) do
          n = n + Fk:getCardById(id).number
        end
        if n > 10 and not to.dead then
          room:damage{
            from = player,
            to = to,
            damage = 1,
            damageType = fk.FireDamage,
            skillName = tj061__zhanmeng.name,
          }
        end
      end
    end
  end,
})

tj061__zhanmeng:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return player:getMark("@tj061__zhanmeng_delay") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@tj061__zhanmeng_delay-turn", player:getMark("@tj061__zhanmeng_delay"))
    room:setPlayerMark(player, "@tj061__zhanmeng_delay", 0)
  end,
})

tj061__zhanmeng:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:getMark("@tj061__zhanmeng_delay-turn") == data.card.trueName
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@tj061__zhanmeng_delay-turn", 0)
    local cards = {}
    for i = #room.draw_pile, 1, -1 do
      local id = room.draw_pile[i]
      if Fk:getCardById(id).is_damage_card then
        table.insert(cards, id)
        break
      end     
    end
    if #cards > 0 then
      room:moveCards({
        ids = cards,
        to = player,
        toArea = Card.PlayerHand,
        moveReason = fk.ReasonJustMove,
        proposer = player,
        skillName = tj061__zhanmeng.name,
      })
    end
  end,
})

tj061__zhanmeng:addLoseEffect(function (self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "zhanmeng1", 0)
  room:setPlayerMark(player, "zhanmeng2", 0)
  room:setPlayerMark(player, "zhanmeng3", 0)
end)

-- 有牌的敌人时优先令其弃两张（可能再受火伤），其次拿非伤害牌，再次预约伤害牌；每项每回合一次，用掉不亏
local function zhanmengEnemies(ai)
  return table.filter(ai.room:getOtherPlayers(ai.player, false), function(p)
    return ai:isEnemy(p) and not p:isNude()
  end)
end
tj061__zhanmeng:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "zhanmeng3") and #zhanmengEnemies(ai) > 0 then
      return { "zhanmeng3" }, 1
    end
    for _, c in ipairs({ "zhanmeng1", "zhanmeng2" }) do
      if table.contains(choices, c) then return { c }, 1 end
    end
    return { "Cancel" }, 0
  end,
})
tj061__zhanmeng:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, n = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and #p:getCardIds("he") > n then best, n = p, #p:getCardIds("he") end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tj061__zhanmeng
