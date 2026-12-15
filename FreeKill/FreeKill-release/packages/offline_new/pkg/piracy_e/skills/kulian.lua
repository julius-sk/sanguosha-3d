local kulian = fk.CreateSkill {
  name = "kulian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["kulian"] = "酷练",
  [":kulian"] = "锁定技，游戏开始时，进行<a href=':horse_racing'>赛马</a>。",

  ["horse_racing"] = "赛马",
  [":horse_racing"] = "所有角色依次从牌堆中随机使用一张坐骑牌和一张<a href=':ofl__horsewhip'>【马鞭】</a>，然后开始比赛。<br>"..
  "参赛守则：<br>1.拥有【马鞭】的角色称为选手。<br>"..
  "2.每轮开始时，随机翻开两张赛马奖励，当前轮次结束时执行效果。<br>"..
  "3.装备坐骑的选手使用牌无距离限制，每回合首次对其他选手造成伤害后摸一张牌。<br>"..
  "4.当一名选手失去【马鞭】后，称为“退赛”。<br>"..
  "5.赛马奖励使用完后，重洗奖励牌堆。<br>"..
  "6.快乐第一，比赛第二。",

  ["@[:]horse_racing_rewards1-round"] = "赛马奖励",
  ["@[:]horse_racing_rewards2-round"] = "赛马奖励",
  ["@@horse_racing"] = "赛马",

  ["horse_racing_rewards1"] = "装备区牌",
  ["horse_racing_rewards2"] = "击杀数",
  ["horse_racing_rewards3"] = "使用牌",
  ["horse_racing_rewards4"] = "造成伤害",
  ["horse_racing_rewards5"] = "手牌数",
  ["horse_racing_rewards6"] = "体力值",
  ["horse_racing_rewards7"] = "受到伤害",
  [":horse_racing_rewards1"] = "唯一最多的角色<br>奖励：获得一名其他角色所有手牌",
  [":horse_racing_rewards2"] = "唯一最多的角色<br>奖励：执行一个额外出牌阶段",
  [":horse_racing_rewards3"] = "唯一最多的角色<br>奖励：摸五张牌",
  [":horse_racing_rewards4"] = "唯一最多的角色<br>奖励：本局游戏使用【杀】伤害+1",
  [":horse_racing_rewards5"] = "唯一最多的角色<br>奖励：手牌上限改为体力上限",
  [":horse_racing_rewards6"] = "唯一最多的角色<br>奖励：+1点体力上限",
  [":horse_racing_rewards7"] = "唯一最多的角色<br>奖励：回复所有体力",

  ["#horse_racing-choose"] = "获得一名其他角色所有手牌",
  ["@horse_racing_slash"] = "杀伤害+",
}

local function isHorseman(player)
  return table.find(player:getEquipCards(Card.SubtypeTreasure), function (c)
    return c.trueName == "horsewhip"
  end)
end

---@param player ServerPlayer
local function doReward(player, reward)
  local room = player.room
  if reward == "1" then
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:isKongcheng()
    end)
    if #targets > 0 then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = "horse_racing",
        prompt = "#horse_racing-choose",
        cancelable = false,
      })[1]
      room:obtainCard(player, to:getCardIds("h"), false, fk.ReasonPrey, player, "horse_racing")
    end
  elseif reward == "2" then
    player:gainAnExtraPhase(player.Play)
  elseif reward == "3" then
    player:drawCards(5, "horse_racing")
  elseif reward == "4" then
    room:addPlayerMark(player, "@horse_racing_slash", 1)
  elseif reward == "5" then
    room:setPlayerMark(player, "horse_racing_maxcards", 1)
  elseif reward == "6" then
    room:changeMaxHp(player, 1)
  elseif reward == "7" then
    if player:isWounded() then
      room:recover({
        who = player,
        num = player.maxHp - player.hp,
        recoverBy = player,
        skillName = "horse_racing",
      })
    end
  end
end

kulian:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(kulian.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:doIndicate(player, room.alive_players)
    local players = table.simpleClone(room:getAlivePlayers())
    room:setBanner("@@horse_racing","horse_racing")
    for _, p in ipairs(players) do
      if not p.dead then
        local cards = {}
        for i = 1, #room.draw_pile, 1 do
          local card = Fk:getCardById(room.draw_pile[i])
          if (card.sub_type == Card.SubtypeOffensiveRide or card.sub_type == Card.SubtypeDefensiveRide) and
            p:canUse(card) and not p:prohibitUse(card) then
            table.insertIfNeed(cards, card)
          end
        end
        if #cards > 0 then
          local horse = cards[math.random(1, #cards)]
          room:useCard{
            from = p,
            tos = {p},
            card = horse,
          }
        end
      end
      if not p.dead then
        local card = room:printCard("ofl__horsewhip", Card.Heart, 13)
        if p:canUse(card) and not p:prohibitUse(card) then
          room:useCard{
            from = p,
            tos = { p },
            card = card,
          }
        end
      end
    end
  end,
})

kulian:addEffect(fk.RoundStart, {
  mute = true,
  is_delay_effect = true,
  priority = 0,
  can_trigger = function (self, event, target, player, data)
    return player.seat == 1 and player.room:getBanner("@@horse_racing")=="horse_racing"
  end,
  on_trigger = function (self, event, target, player, data)
    local room = player.room
    local rewards = room:getBanner("horse_racing_rewards") or { 1, 2, 3, 4, 5, 6, 7 }
    local new_rewards = room:tableRandomPick(rewards, 2)
    for i = 1, #new_rewards do
      room:setBanner("@[:]horse_racing_rewards"..i.."-round", "horse_racing_rewards"..new_rewards[i])
      table.removeOne(rewards, new_rewards[i])
    end
    room:setBanner("horse_racing_rewards", #rewards > 1 and rewards or nil)
  end,
})

kulian:addEffect(fk.RoundEnd, {
  mute = true,
  is_delay_effect = true,
  priority = 0,
  can_trigger = function (self, event, target, player, data)
    return player.seat == 1 and player.room:getBanner("@@horse_racing")=="horse_racing"
  end,
  on_trigger = function (self, event, target, player, data)
    local room = player.room
    for i = 1, 2 do
      local banner = room:getBanner("@[:]horse_racing_rewards"..i.."-round")
      if banner then
        local reward = string.sub(banner, 21)
        local winners = table.filter(room.players, function (p)
          return table.every(room.players, function (q)
            if reward == "1" then
              return #p:getCardIds("e") >= #q:getCardIds("e")
            elseif reward == "2" then
              local function rewardCount(to)
                return #room.logic:getEventsOfScope(GameEvent.Death, 1, function (e)
                  return e.data.killer == to
                end, Player.HistoryRound)
              end
              return rewardCount(p) >= rewardCount(q)
            elseif reward == "3" then
              local function rewardCount(to)
                return #room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
                  return e.data.from == to
                end, Player.HistoryRound)
              end
              return rewardCount(p) >= rewardCount(q)
            elseif reward == "4" then
              local function rewardCount(to)
                local n = 0
                room.logic:getActualDamageEvents(1, function (e)
                  if e.data.from == to then
                    n = n + e.data.damage
                  end
                end, Player.HistoryRound)
                return n
              end
              return rewardCount(p) >= rewardCount(q)
            elseif reward == "5" then
              return p:getHandcardNum() >= q:getHandcardNum()
            elseif reward == "6" then
              return p.hp >= q.hp
            elseif reward == "7" then
              local function rewardCount(to)
                local n = 0
                room.logic:getActualDamageEvents(1, function (e)
                  if e.data.to == to then
                    n = n + e.data.damage
                  end
                end, Player.HistoryRound)
                return n
              end
              return rewardCount(p) >= rewardCount(q)
            end
          end)
        end)
        for _, p in ipairs(room:getAlivePlayers(true)) do
          if p:hasSkill("chaoxuan") then
            doReward(p, reward)
          end
        end
        if #winners == 1 and not winners[1].dead then
          doReward(winners[1], reward)
        end
      end
    end
  end,
})

kulian:addEffect(fk.Damage, {
  mute = true,
  is_delay_effect = true,
  priority = 0,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and isHorseman(player) and not isHorseman(data.to) and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 and player.room:getBanner("@@horse_racing")=="horse_racing"
  end,
  on_trigger = function (self, event, target, player, data)
    player:drawCards(1, "horse_racing")
  end,
})

kulian:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return card and isHorseman(player) and
      #player:getEquipCards(Card.SubtypeOffensiveRide) + #player:getEquipCards(Card.SubtypeDefensiveRide) > 0
  end,
})

kulian:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@horse_racing_slash") > 0 and data.card.trueName == "slash"
    and player.room:getBanner("@@horse_racing")=="horse_racing"
  end,
  on_refresh = function (self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + player:getMark("@horse_racing_slash")
  end,
})

kulian:addEffect("maxcards", {
  fixed_func = function (self, player)
    if player:getMark("horse_racing_maxcards") > 0 then
      return player.maxHp
    end
  end,
})

return kulian
