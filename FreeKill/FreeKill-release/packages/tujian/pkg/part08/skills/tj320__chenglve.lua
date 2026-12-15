-- General: 许攸 (tj320__xuyou) / Skill: 成略 (tj320__chenglve)
-- adapted from shzl/pkg/shadow/skills/chenglue.lua (FreeKill community package, GPL-3.0)
local tj320__chenglve = fk.CreateSkill {
  name = "tj320__chenglve",
  tags = {Skill.Switch},
}

Fk:loadTranslationTable{
  ["tj320__chenglve"] = "成略",
  [":tj320__chenglve"] = "转换技，出牌阶段限一次，①你可以摸一张牌，然后弃置两张手牌；②你可以摸两张牌，然后弃置一张手牌。若如此做，直到你下个回合开始时，你第一次使用与弃置牌同名的牌时你获得一个阴阳鱼，你使用与弃置牌花色相同的牌无距离与次数限制，你使用与弃置牌点数相同的牌时可以移动场上一张牌。",

  [":tj320__chenglve_yang"] = "转换技，出牌阶段限一次，<font color=\"#E0DB2F\">阳：你可以摸一张牌，然后弃置两张手牌；</font>" ..
  "阴：你可以摸两张牌，然后弃置一张手牌。若如此做，直到你下个回合开始时，你第一次使用与弃置牌同名的牌时你获得一个阴阳鱼，你使用与弃置牌花色相同的牌无距离与次数限制，你使用与弃置牌点数相同的牌时可以移动场上一张牌。",
  [":tj320__chenglve_yin"] = "转换技，出牌阶段限一次，阳：你可以摸一张牌，然后弃置两张手牌；"..
  "<font color=\"#E0DB2F\">阴：你可以摸两张牌，然后弃置一张手牌。</font>若如此做，直到你下个回合开始时，你第一次使用与弃置牌同名的牌时你获得一个阴阳鱼，你使用与弃置牌花色相同的牌无距离与次数限制，你使用与弃置牌点数相同的牌时可以移动场上一张牌。",

  ["#tj320__chenglve-active"] = "成略：摸%arg张牌，弃置%arg2张手牌，直到你下回合开始，使用这些花色的牌无距离次数限制",
  ["#tj320__chenglve-discard"] = "成略：弃置%arg张手牌，直到你下回合开始，使用这些花色的牌无距离和次数限制",
  ["#tj320__chenglve-move"] = "成略：你可以移动场上一张牌",
  ["@tj320__chenglve"] = "成略",

}

tj320__chenglve:addEffect("active", {
  anim_type = "switch",
  prompt = function (self, player)
    return player:getSwitchSkillState("tj320__chenglve", false) == fk.SwitchYang and "#tj320__chenglve-active:::1:2" or "#tj320__chenglve-active:::2:1"
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(tj320__chenglve.name, Player.HistoryPhase) < 1
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local isYang = effect.switch_state == fk.SwitchYang

    player:drawCards(isYang and 1 or 2, tj320__chenglve.name)
    if player.dead then return end

    local num = isYang and 2 or 1
    local toDiscard = room:askToDiscard(player, {
      min_num = num,
      max_num = num,
      include_equip = false,
      skill_name = tj320__chenglve.name,
      cancelable = false,
      prompt = "#tj320__chenglve-discard:::"..num,
      skip = true,
    })
    if #toDiscard == 0 then return end
    -- 新一次发动覆盖上一次的记录
    room:setPlayerMark(player, "@tj320__chenglve", 0)
    room:setPlayerMark(player, "tj320__chenglve_names", 0)
    room:setPlayerMark(player, "tj320__chenglve_numbers", 0)
    for _, id in ipairs(toDiscard) do
      local c = Fk:getCardById(id)
      room:addTableMarkIfNeed(player, "tj320__chenglve_names", c.trueName)
      if c.number > 0 then room:addTableMarkIfNeed(player, "tj320__chenglve_numbers", c.number) end
    end

    for _, id in ipairs(toDiscard) do
      local suit = Fk:getCardById(id):getSuitString(true)
      if suit ~= "log_nosuit" then
        room:addTableMarkIfNeed(player, "@tj320__chenglve", suit)
      end
    end
    room:throwCard(toDiscard, tj320__chenglve.name, player, player)
  end,
})
tj320__chenglve:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("@tj320__chenglve"), data.card:getSuitString(true))
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})
tj320__chenglve:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    local mark = player:getTableMark("@tj320__chenglve")
    if #mark > 0 then
      return card and card:matchVSPattern(".|.|" ..
        table.concat(table.map(mark, function(suit) return string.sub(suit, 5) end), ","))
    end
  end,
  bypass_distances = function(self, player, skill, card)
    local mark = player:getTableMark("@tj320__chenglve")
    if #mark > 0 then
      return card and card:matchVSPattern(".|.|" ..
        table.concat(table.map(mark, function(suit) return string.sub(suit, 5) end), ","))
    end
  end,
})

-- 直到你下个回合开始
tj320__chenglve:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and (player:getMark("@tj320__chenglve") ~= 0 or player:getMark("tj320__chenglve_names") ~= 0 or
      player:getMark("tj320__chenglve_numbers") ~= 0)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@tj320__chenglve", 0)
    room:setPlayerMark(player, "tj320__chenglve_names", 0)
    room:setPlayerMark(player, "tj320__chenglve_numbers", 0)
  end,
})

-- 第一次使用与弃置牌同名的牌时获得一个阴阳鱼（yin-yang fish，公共机制在 part02）
tj320__chenglve:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("tj320__chenglve_names"), data.card.trueName)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj320__chenglve_names", 0)
    room:addPlayerMark(player, "@tj02__yinyangfish", 1)
    room:handleAddLoseSkills(player, "tj02__yinyangfish&", nil, false, true)
  end,
})

-- 使用与弃置牌点数相同的牌时可以移动场上一张牌
tj320__chenglve:addEffect(fk.CardUsing, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.card.number > 0 and
      table.contains(player:getTableMark("tj320__chenglve_numbers"), data.card.number) and
      #player.room:canMoveCardInBoard() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local tos = player.room:askToChooseToMoveCardInBoard(player, {
      skill_name = tj320__chenglve.name,
      prompt = "#tj320__chenglve-move",
      cancelable = true,
    })
    if #tos == 2 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local tos = event:getCostData(self).tos
    player.room:askToMoveCardInBoard(player, {
      target_one = tos[1],
      target_two = tos[2],
      skill_name = tj320__chenglve.name,
    })
  end,
})

-- AI：出牌阶段先用（阴：摸二弃一总用；阳：摸一弃二要有两张以上手牌），弃最不值钱的手牌；
-- 点数相同时只做「敌人装备 → 己方空栏」的移动。
local function chenglveMove(ai)
  for _, a in ipairs(ai.room.alive_players) do
    if ai:isEnemy(a) then
      for _, b in ipairs(ai.room.alive_players) do
        if ai:isFriend(b) and a:canMoveCardsInBoardTo(b, "e") and not b:canMoveCardsInBoardTo(a, "e") then
          return { a, b }
        end
      end
    end
  end
end
tj320__chenglve:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 8,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "choose_players_to_move_card_in_board" then
      local plan = chenglveMove(ai)
      if plan then return { {}, plan }, 1 end
      return nil
    end
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local yang = ai.player:getSwitchSkillState(self.skill_name, false) == fk.SwitchYang
    if yang and ai.player:getHandcardNum() < 2 then return nil end
    return { {}, {} }, yang and 20 or 60
  end,
})
tj320__chenglve:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, data.min_num + 1), 0
  end,
})

return tj320__chenglve
