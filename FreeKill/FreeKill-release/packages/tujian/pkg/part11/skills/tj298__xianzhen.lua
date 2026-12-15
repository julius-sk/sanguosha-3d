-- General: 军高顺 (tj298__jungaoshun) / Skill: 陷阵 (tj298__xianzhen)  -- original
local xianzhen = fk.CreateSkill {
  name = "tj298__xianzhen",
}

Fk:loadTranslationTable{
  ["tj298__xianzhen"] = "陷阵",
  [":tj298__xianzhen"] = "出牌阶段限一次，你可以与一名角色拼点：若你赢，你获得双方的拼点牌，本回合你无视该角色的防具、对其使用牌没有距离和次数限制，且你本回合使用牌对其造成伤害时，此伤害+1（每种牌名限一次）。",
  ["#tj298__xianzhen"] = "陷阵：与一名角色拼点，若赢，获得拼点牌，本回合无视其防具、对其用牌无距离次数限制且伤害+1",
  ["@@tj298__xianzhen-turn"] = "陷阵",
}

xianzhen:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj298__xianzhen",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(xianzhen.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and player:canPindian(to_select)
  end,
  on_use = function(self, room, effect)
    local player, to = effect.from, effect.tos[1]
    local pindian = player:pindian({ to }, xianzhen.name)
    if pindian.results[to].winner ~= player or player.dead then return end
    local ids = {}
    for _, c in ipairs{ pindian.fromCard, pindian.results[to].toCard } do
      if c and room:getCardArea(c) == Card.DiscardPile then
        table.insertTableIfNeed(ids, Card:getIdList(c))
      end
    end
    if #ids > 0 then
      room:obtainCard(player, ids, true, fk.ReasonJustMove, player, xianzhen.name)
    end
    if to.dead then return end
    room:addTableMarkIfNeed(player, "tj298__xianzhen-turn", to.id)
    room:setPlayerMark(to, "@@tj298__xianzhen-turn", 1)
    room:addPlayerMark(to, MarkEnum.MarkArmorNullified)
    room:addPlayerMark(to, "tj298__xianzhen_armor-turn")
  end,
})

xianzhen:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and to and table.contains(player:getTableMark("tj298__xianzhen-turn"), to.id)
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and to and table.contains(player:getTableMark("tj298__xianzhen-turn"), to.id)
  end,
})

xianzhen:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.find(data.tos, function(p)
      return table.contains(player:getTableMark("tj298__xianzhen-turn"), p.id)
    end)
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

-- 「无视防具」到回合结束为止
xianzhen:addEffect(fk.TurnEnd, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return player:getMark("tj298__xianzhen_armor-turn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, MarkEnum.MarkArmorNullified, player:getMark("tj298__xianzhen_armor-turn"))
    room:setPlayerMark(player, "tj298__xianzhen_armor-turn", 0)
  end,
})

xianzhen:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and data.card and table.contains(player:getTableMark("tj298__xianzhen-turn"), data.to.id) and
      not table.contains(player:getTableMark("tj298__xianzhen_names-turn"), data.card.trueName)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addTableMark(player, "tj298__xianzhen_names-turn", data.card.trueName)
    data:changeDamage(1)
  end,
})

-- AI（出牌阶段）：手里有点数 ≥ 10 的牌且还有别的手牌时，与手牌最少的敌人拼点。
xianzhen:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    if player:getHandcardNum() < 2 or not table.find(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).number >= 10
    end) then return nil end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if best then return { {}, { best } }, 60 end
  end,
})

return xianzhen
