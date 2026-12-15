-- General: 谋曹真曹休 (tj090__moucaozhencaoxiu) / Skill: 督御
-- original
local duyu = fk.CreateSkill {
  name = "tj090__duyu",
}

Fk:loadTranslationTable{
  ["tj090__duyu"] = "督御",
  [":tj090__duyu"] = "当你使用【杀】或决斗指定目标后，你可以令其选择一项：1.弃置等同你攻击范围内的人数张手牌（至多为5）然后令你摸X张牌（X为你的装备数），然后弃置你的武器牌；2.令此牌对其伤害+1且进行一次判定：若结果为红色，此牌不能被响应且该牌结算完毕后直到其下个回合结束其不能使用黑色牌；若结果为黑色，此牌不计入次数限制且直到其下个回合结束其不能使用红色牌。",

  ["#tj090__duyu-invoke"] = "督御：是否令 %dest 选择一项（弃置手牌令你摸牌，或令此牌对其伤害+1并判定）？",
  ["#tj090__duyu-discard"] = "督御：弃置%arg张手牌令 %src 摸牌并弃置其武器牌；或点“取消”令此牌对你伤害+1并判定",
  ["tj090__duyu_choice1"] = "令%src摸牌，然后弃置其武器牌",
  ["tj090__duyu_choice2"] = "此牌对你伤害+1并进行判定",
  ["@@tj090__duyu_black"] = "督御 禁黑",
  ["@@tj090__duyu_red"] = "督御 禁红",
}

-- mark value: number of the target's own turn ends that still have to pass
local function setBan(room, to, mark)
  room:setPlayerMark(to, mark, room.current == to and 2 or 1)
end

duyu:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(duyu.name) and
      (data.card.trueName == "slash" or data.card.trueName == "duel") and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = duyu.name,
      prompt = "#tj090__duyu-invoke::"..data.to.id,
    }) then
      event:setCostData(self, {tos = {data.to}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.to
    local n = math.min(5, #table.filter(room:getOtherPlayers(player, false), function(p)
      return player:inMyAttackRange(p)
    end))
    local first = false
    if n == 0 then
      first = room:askToChoice(to, {
        choices = { "tj090__duyu_choice1:"..player.id, "tj090__duyu_choice2" },
        skill_name = duyu.name,
      }) ~= "tj090__duyu_choice2"
    elseif to:getHandcardNum() >= n then
      local cards = room:askToDiscard(to, {
        min_num = n,
        max_num = n,
        include_equip = false,
        skill_name = duyu.name,
        cancelable = true,
        prompt = "#tj090__duyu-discard:"..player.id.."::"..n,
      })
      first = #cards > 0
    end
    if first then
      if player.dead then return end
      local x = #player:getCardIds("e")
      if x > 0 then
        player:drawCards(x, duyu.name)
      end
      if player.dead then return end
      local weapons = player:getEquipments(Card.SubtypeWeapon)
      if #weapons > 0 then
        room:throwCard(weapons, duyu.name, player, to)
      end
      return
    end
    data.additionalDamage = (data.additionalDamage or 0) + 1
    if to.dead then return end
    local judge = {
      who = to,
      reason = duyu.name,
      pattern = ".",
    }
    room:judge(judge)
    if not judge.card then return end
    if judge.card.color == Card.Red then
      data:setDisresponsive(table.simpleClone(room.players))
      data.extra_data = data.extra_data or {}
      data.extra_data.tj090__duyu_black = data.extra_data.tj090__duyu_black or {}
      table.insertIfNeed(data.extra_data.tj090__duyu_black, to.id)
    elseif judge.card.color == Card.Black then
      if not data.use.extraUse then
        data.use.extraUse = true
        player:addCardUseHistory(data.card.trueName, -1)
      end
      if not to.dead then
        setBan(room, to, "@@tj090__duyu_red")
      end
    end
  end,
})

-- after the card is settled, the targets that judged red cannot use black cards
duyu:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.extra_data and data.extra_data.tj090__duyu_black
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, id in ipairs(data.extra_data.tj090__duyu_black) do
      local p = room:getPlayerById(id)
      if p and not p.dead then
        setBan(room, p, "@@tj090__duyu_black")
      end
    end
  end,
})

duyu:addEffect(fk.TurnEnd, {
  can_refresh = function(self, event, target, player, data)
    return target == player and
      (player:getMark("@@tj090__duyu_black") > 0 or player:getMark("@@tj090__duyu_red") > 0)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, mark in ipairs({ "@@tj090__duyu_black", "@@tj090__duyu_red" }) do
      if player:getMark(mark) > 0 then
        room:removePlayerMark(player, mark, 1)
      end
    end
  end,
})

duyu:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if card then
      return (card.color == Card.Black and player:getMark("@@tj090__duyu_black") > 0) or
        (card.color == Card.Red and player:getMark("@@tj090__duyu_red") > 0)
    end
  end,
})

-- AI (user): either branch hurts the target, so invoke on enemies only
duyu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})
-- AI (target, has to discard n cards): pay the cards only when the extra damage could be lethal-ish
duyu:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local n = ai.data[4].min_num
    local cards = ai:getEnabledCards()
    if ai.player.hp > 2 or #cards < n then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, n + 1), 0
  end,
})
-- AI (target, nothing to discard): option 1 costs the target nothing, take it
duyu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    for _, c in ipairs(choices) do
      if c:startsWith("tj090__duyu_choice1") then return { c }, 1 end
    end
    return { choices[1] }, 0
  end,
})

return duyu
