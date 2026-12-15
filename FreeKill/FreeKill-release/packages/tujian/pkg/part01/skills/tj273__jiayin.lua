-- General: tj273__lediaochan (乐貂蝉)  Skill: tj273__jiayin (葭音)
-- original
local jiayin = fk.CreateSkill {
  name = "tj273__jiayin",
}

Fk:loadTranslationTable{
  ["tj273__jiayin"] = "葭音",
  [":tj273__jiayin"] = "当男性角色使用【杀】或普通锦囊牌指定你为唯一目标时，你可以令其猜测你手牌中的“檀板”牌数；若其猜错，此牌对你无效且你获得之；若其猜对，你展示所有手牌，此技能直到你的回合开始时失效。",

  ["#tj273__jiayin-invoke"] = "葭音：是否令 %dest 猜测你手牌中的“檀板”牌数？猜错则%arg对你无效且你获得之",
  ["#tj273__jiayin-guess"] = "葭音：猜测 %src 手牌中的“檀板”牌数",
  ["#tj273__jiayin_guess"] = "%from 猜测 %to 的“檀板”牌数为 %arg，%arg2",
  ["tj273__jiayin_right"] = "猜对了",
  ["tj273__jiayin_wrong"] = "猜错了",
}

jiayin:addEffect(fk.TargetSpecifying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiayin.name) and target and target ~= player and target:isMale() and
      data.to == player and #data.use.tos == 1 and
      (data.card.trueName == "slash" or data.card:isCommonTrick())
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = jiayin.name,
      prompt = "#tj273__jiayin-invoke::"..target.id..":"..data.card:toLogString(),
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = #table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id):getMark("@@tj273__tanban-inhand") > 0
    end)
    local right = false
    if not target.dead then
      local choices = {}
      for i = 0, math.min(5, player:getHandcardNum()) do
        table.insert(choices, tostring(i))
      end
      local choice = room:askToChoice(target, {
        choices = choices,
        skill_name = jiayin.name,
        prompt = "#tj273__jiayin-guess:"..player.id,
      })
      -- no answer counts as guessing the first option
      if choice == nil or choice == "" then choice = choices[1] end
      right = tonumber(choice) == n
      room:sendLog{
        type = "#tj273__jiayin_guess",
        from = target.id,
        to = {player.id},
        arg = choice,
        arg2 = right and "tj273__jiayin_right" or "tj273__jiayin_wrong",
        toast = true,
      }
    end
    if right then
      if not player:isKongcheng() then
        player:showCards(player:getCardIds("h"))
      end
      if not player.dead then
        room:invalidateSkill(player, jiayin.name, nil, jiayin.name)
        room:setPlayerMark(player, "tj273__jiayin_off", 1)
      end
    else
      data.use.nullifiedTargets = data.use.nullifiedTargets or {}
      table.insertIfNeed(data.use.nullifiedTargets, player)
      if not player.dead and room:getCardArea(data.card) == Card.Processing then
        room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, jiayin.name)
      end
    end
  end,
})

-- the skill comes back at the start of your turn
jiayin:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("tj273__jiayin_off") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj273__jiayin_off", 0)
    room:validateSkill(player, jiayin.name, nil, jiayin.name)
  end,
})

jiayin:addLoseEffect(function (self, player, is_death)
  local room = player.room
  if player:getMark("tj273__jiayin_off") > 0 then
    room:setPlayerMark(player, "tj273__jiayin_off", 0)
    room:validateSkill(player, jiayin.name, nil, jiayin.name)
  end
end)

-- AI：来源不是队友就发动（猜错则此牌无效并归你）。被要求猜数的一方（对手）随机猜，不偏向某个数。
jiayin:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local id = tonumber((ai.data[2]:split("::")[2] or ""):split(":")[1])
    local from = id and ai.room:getPlayerById(id)
    return not (from and ai:isFriend(from))
  end,
})

jiayin:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    return { table.random(ai.data[1]) }, 1
  end,
})

return jiayin
