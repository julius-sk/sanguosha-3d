-- General: 谋简雍孙乾 (tj129__moujianyongsunqian) / Skill: 雅说 (tj129__yashuo)
-- original
local yashuo = fk.CreateSkill {
  name = "tj129__yashuo",
}

Fk:loadTranslationTable{
  ["tj129__yashuo"] = "雅说",
  [":tj129__yashuo"] = "其他角色使用牌指定距离其大于1的角色为唯一目标时，你可与其拼点，若你赢，你令此牌无效并获得此牌；若你没赢，你成为此牌的额外目标然后你可将任意牌交给一名其他角色，且此技能本回合失效。",

  ["#tj129__yashuo-invoke"] = "雅说：%src 对 %dest 使用了%arg，你可以与 %src 拼点：若赢，此牌无效且你获得之；否则你成为额外目标",
  ["#tj129__yashuo-give"] = "雅说：你可以将任意张牌交给一名其他角色",
}

yashuo:addEffect(fk.TargetSpecifying, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yashuo.name) and target ~= player and data.firstTarget and
      player:getMark("tj129__yashuo_invalid-turn") == 0 and
      data:isOnlyTarget(data.to) and data.to ~= target and target:distanceTo(data.to) > 1 and
      not target.dead and player:canPindian(target)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = yashuo.name,
      prompt = "#tj129__yashuo-invoke:"..target.id..":"..data.to.id..":"..data.card:toLogString(),
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local pindian = player:pindian({target}, yashuo.name)
    if pindian.results[target] and pindian.results[target].winner == player then
      -- the card is nullified and you obtain it
      data.use.nullifiedTargets = table.simpleClone(room.players)
      if not player.dead and #Card:getIdList(data.card) > 0 and room:getCardArea(data.card) == Card.Processing then
        room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, yashuo.name)
      end
    else
      if player.dead then return end
      room:setPlayerMark(player, "tj129__yashuo_invalid-turn", 1)
      -- you become an extra target (when legal: not already a target, not delayed trick / equip)
      if not table.contains(data.use.tos, player) and data.card.type ~= Card.TypeEquip and
        data.card.sub_type ~= Card.SubtypeDelayedTrick and not target:isProhibited(player, data.card) then
        data:addTarget(player)
      end
      if player:isNude() or #room:getOtherPlayers(player, false) == 0 then return end
      local tos, cards = room:askToChooseCardsAndPlayers(player, {
        min_card_num = 1,
        max_card_num = 999,
        targets = room:getOtherPlayers(player, false),
        min_num = 1,
        max_num = 1,
        skill_name = yashuo.name,
        prompt = "#tj129__yashuo-give",
        cancelable = true,
      })
      if #tos > 0 and #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, tos[1], fk.ReasonGive, yashuo.name, nil, false, player)
      end
    end
  end,
})

-- AI: 敌方用牌指定远处角色时，手里有大点数牌（含巧纵加成）才拼点；没赢时把多余手牌交给队友
yashuo:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local parts = ai.data[2]:split(":")
    local from = ai.room:getPlayerById(tonumber(parts[2]))
    if not (from and ai:isEnemy(from)) then return false end
    local bonus = ai.player:getMark("@tj129__qiaozong_pindian")
    return table.find(ai.player:getCardIds("h"), function(id)
      return Fk:getCardById(id).number + bonus >= 11
    end) ~= nil
  end,
})
local function yashuoPlan(ai)
  if ai.mem.tj129_yashuo ~= nil then return ai.mem.tj129_yashuo end
  local plan, player = false, ai.player
  local extra = player:getHandcardNum() - player.hp
  if extra > 0 then
    local friend
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not friend or p:getHandcardNum() < friend:getHandcardNum()) then friend = p end
    end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return table.contains(player:getCardIds("h"), id)
    end)
    ai:sortCards(cards, "keep_value")
    if friend and #cards > 0 then plan = { friend, table.slice(cards, 1, math.min(extra, #cards) + 1) } end
  end
  ai.mem.tj129_yashuo = plan
  return plan
end
yashuo:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = yashuoPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = yashuoPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return yashuo
