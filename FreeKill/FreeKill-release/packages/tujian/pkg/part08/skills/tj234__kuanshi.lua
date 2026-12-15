-- General: 阚泽 (tj234__hanze)
-- Skill: 宽释 (tj234__kuanshi)
-- original (the embedded "下书" routine is adapted from ol/pkg/xinghe/skills/xiashu.lua)

local kuanshi = fk.CreateSkill{
  name = "tj234__kuanshi",
}

Fk:loadTranslationTable{
  ["tj234__kuanshi"] = "宽释",
  [":tj234__kuanshi"] = "当你受到伤害后，你可令至多X名角色按当前回合角色顺时针或逆时针依次选择一项(X为你已损失的体力值):1.移动场上一张牌；2.弃置所有手牌并摸两张牌；3.弃置装备区所有牌并回复1点体力。然后若你的体力值与手牌数之和为全场唯一最小，你可以发动一次“下书”。",

  ["#tj234__kuanshi-choose"] = "宽释：你可以令至多%arg名角色依次选择一项",
  ["#tj234__kuanshi-order"] = "宽释：选择这些角色的结算顺序",
  ["tj234__kuanshi_clockwise"] = "从当前回合角色起顺时针",
  ["tj234__kuanshi_anticlockwise"] = "从当前回合角色起逆时针",
  ["#tj234__kuanshi-choice"] = "宽释：请选择一项",
  ["tj234__kuanshi_move"] = "移动场上一张牌",
  ["tj234__kuanshi_hand"] = "弃置所有手牌并摸两张牌",
  ["tj234__kuanshi_equip"] = "弃置装备区所有牌并回复1点体力",
  ["#tj234__kuanshi-move"] = "宽释：请选择两名角色，移动场上的一张牌",
  ["#tj234__kuanshi-xiashu"] = "宽释：你可以发动一次“下书”，将所有手牌交给一名其他角色",
}

-- perform one "下书": give all hand cards to another role, it reveals some, you take one part
---@param player ServerPlayer
---@param to ServerPlayer
local function doXiashu(player, to)
  local room = player.room
  local skill_name = "tj234__xiashu"
  room:moveCardTo(player:getCardIds("h"), Card.PlayerHand, to, fk.ReasonGive, skill_name, nil, false, player)
  if player.dead or to.dead or to:isKongcheng() then return end
  local cards = room:askToCards(to, {
    min_num = 0,
    max_num = 999,
    include_equip = false,
    skill_name = skill_name,
    prompt = "#tj234__xiashu-card:"..player.id,
    cancelable = true,
  })
  if #cards > 0 then
    to:showCards(cards)
  end
  if player.dead or to.dead then return end
  local choices = {}
  if #cards > 0 then
    table.insert(choices, "tj234__xiashu_show")
  end
  local x = to:getHandcardNum() - #cards
  if x > 0 then
    table.insert(choices, "tj234__xiashu_noshow:::" .. tostring(x))
  end
  if #choices == 0 then return end
  local choice = room:askToViewCardsAndChoice(player, {
    cards = cards,
    choices = choices,
    skill_name = skill_name,
    prompt = "#tj234__xiashu-choice::"..to.id,
  })
  if choice == nil or choice == "" then choice = choices[1] end
  if choice ~= "tj234__xiashu_show" then
    cards = table.filter(to:getCardIds("h"), function (id)
      return not table.contains(cards, id)
    end)
  end
  if #cards > 0 then
    room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, skill_name, nil, choice == "tj234__xiashu_show", player)
  end
end

kuanshi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuanshi.name) and player:getLostHp() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = player:getLostHp(),
      targets = room.alive_players,
      skill_name = kuanshi.name,
      prompt = "#tj234__kuanshi-choose:::"..player:getLostHp(),
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, {tos = tos})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = table.simpleClone(event:getCostData(self).tos)
    -- seat order starting from the current turn owner (clockwise in this engine = action order)
    room:sortByAction(tos)
    if #tos > 1 then
      local order = room:askToChoice(player, {
        choices = { "tj234__kuanshi_clockwise", "tj234__kuanshi_anticlockwise" },
        skill_name = kuanshi.name,
        prompt = "#tj234__kuanshi-order",
      })
      if order == "tj234__kuanshi_anticlockwise" then
        local first = nil
        if tos[1] == room.current then
          first = table.remove(tos, 1)
        end
        tos = table.reverse(tos)
        if first then
          table.insert(tos, 1, first)
        end
      end
    end
    for _, p in ipairs(tos) do
      if not p.dead then
        local all_choices = { "tj234__kuanshi_move", "tj234__kuanshi_hand", "tj234__kuanshi_equip" }
        local choices = { "tj234__kuanshi_hand" }
        if #room:canMoveCardInBoard() > 0 then
          table.insert(choices, 1, "tj234__kuanshi_move")
        end
        if #p:getCardIds("e") > 0 then
          table.insert(choices, "tj234__kuanshi_equip")
        end
        local choice = room:askToChoice(p, {
          choices = choices,
          all_choices = all_choices,
          skill_name = kuanshi.name,
          prompt = "#tj234__kuanshi-choice",
        })
        if choice == "tj234__kuanshi_move" then
          local targets = room:askToChooseToMoveCardInBoard(p, {
            prompt = "#tj234__kuanshi-move",
            skill_name = kuanshi.name,
            cancelable = false,
          })
          if #targets == 2 then
            room:askToMoveCardInBoard(p, {
              target_one = targets[1],
              target_two = targets[2],
              skill_name = kuanshi.name,
            })
          end
        elseif choice == "tj234__kuanshi_equip" then
          p:throwAllCards("e", kuanshi.name)
          if not p.dead and p:isWounded() then
            room:recover{
              who = p,
              num = 1,
              recoverBy = player,
              skillName = kuanshi.name,
            }
          end
        else
          p:throwAllCards("h", kuanshi.name)
          if not p.dead then
            p:drawCards(2, kuanshi.name)
          end
        end
      end
    end
    if player.dead or player:isKongcheng() or not player:hasSkill("tj234__xiashu", true) then return end
    local n = player.hp + player:getHandcardNum()
    if table.every(room:getOtherPlayers(player, false), function(p)
      return p.hp + p:getHandcardNum() > n
    end) then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        skill_name = "tj234__xiashu",
        prompt = "#tj234__kuanshi-xiashu",
        cancelable = true,
      })
      if #to > 0 then
        player:broadcastSkillInvoke("tj234__xiashu")
        room:notifySkillInvoked(player, "tj234__xiashu", "control", to)
        doXiashu(player, to[1])
      end
    end
  end,
})

-- AI：只选能从某一项得益的队友（含自己）；各角色按估值选项：移动（敌人装备→己方空栏）、
-- 弃手牌摸二（手牌≤1）、弃装备回血（受伤且装备少）
local function kuanshiMove(ai)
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
local function kuanshiScore(ai, q)
  local ret = { tj234__kuanshi_hand = 80 - 40 * q:getHandcardNum() }
  if kuanshiMove(ai) then ret.tj234__kuanshi_move = 100 end
  if #q:getCardIds("e") > 0 then
    ret.tj234__kuanshi_equip = (q:isWounded() and 200 or 0) - 60 * #q:getCardIds("e")
  end
  return ret
end
kuanshi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local max = ai.data[4].num or 1
    local ret = {}
    for _, q in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(q) and #ret < max then
        local ok = false
        for _, v in pairs(kuanshiScore(ai, q)) do if v > 0 then ok = true end end
        if ok then table.insert(ret, q) end
      end
    end
    return ret, 1
  end,
})
kuanshi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local score = kuanshiScore(ai, ai.player)
    local best, best_v = nil, -9999
    for _, c in ipairs(choices) do
      local v = score[c] or -9999
      if c == "tj234__kuanshi_move" and not score[c] then v = -500 end
      if v > best_v then best, best_v = c, v end
    end
    return { best or choices[1] }, 1
  end,
})
kuanshi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "choose_players_to_move_card_in_board" then
      local plan = kuanshiMove(ai)
      if plan then return { {}, plan }, 1 end
      return nil
    end
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    return nil
  end,
})

return kuanshi
