-- General: 蒋干 (tj053__jianggan) / Skill: 明访
-- 原创实现。判断：
--   * ① 明置：对所有人可见；该牌留在其手牌中期间，其造成和受到的伤害各+1（多张明置牌不叠加）；
--   * ② 赢后「本回合结束阶段可再次拼点」：结束阶段可以与同一名角色再拼点一次，结果同样结算（不再触发下一次）。
local mingfang = fk.CreateSkill {
  name = "tj053__mingfang",
}

Fk:loadTranslationTable{
  ["tj053__mingfang"] = "明访",
  [":tj053__mingfang"] = "① 回合开始时，你可明置一名其他角色的一张手牌，以此法明置的牌在其手牌中时，其造成和受到的伤害+1； ② 出牌阶段开始时，你可与一名其他角色拼点。若你赢，你对其造成1点伤害且本回合结束阶段可再次拼点；若你没赢，你摸一张牌并与其横置。",

  ["#tj053__mingfang-show"] = "明访：你可以明置一名其他角色的一张手牌",
  ["#tj053__mingfang-pindian"] = "明访：你可以与一名其他角色拼点",
  ["#tj053__mingfang-again"] = "明访：是否再次与 %dest 拼点？",
  ["@@tj053__mingfang-inhand"] = "明访",
}

local MARK = "@@tj053__mingfang-inhand"

local function hasShown(p)
  return table.find(p:getCardIds("h"), function(id) return Fk:getCardById(id):getMark(MARK) ~= 0 end) ~= nil
end

-- ① 回合开始时
mingfang:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mingfang.name) and
      table.find(player.room:getOtherPlayers(player, false), function(p) return not p:isKongcheng() end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = table.filter(room:getOtherPlayers(player, false), function(p) return not p:isKongcheng() end),
      min_num = 1,
      max_num = 1,
      skill_name = mingfang.name,
      prompt = "#tj053__mingfang-show",
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local id = room:askToChooseCard(player, { target = to, flag = "h", skill_name = mingfang.name })
    room:setCardMark(Fk:getCardById(id), MARK, 1)
    to:showCards({ id })
  end,
})

mingfang:addEffect("visibility", {
  global = true,
  card_visible = function(self, player, card)
    if card:getMark(MARK) ~= 0 and Fk:currentRoom():getCardArea(card.id) == Card.PlayerHand then
      return true
    end
  end,
})

local dmgSpec = {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    -- 由蒋干结算；同一次伤害里来源和受伤者各自满足条件各+1
    if not player:hasSkill(mingfang.name) then return false end
    local who = event == fk.DamageCaused and data.from or data.to
    return who and hasShown(who)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
}
mingfang:addEffect(fk.DamageCaused, dmgSpec)
mingfang:addEffect(fk.DamageInflicted, dmgSpec)

local function doPindian(player, to, again)
  local room = player.room
  local pd = player:pindian({ to }, mingfang.name)
  if pd.results[to].winner == player then
    if not to.dead then
      room:damage{ from = player, to = to, damage = 1, skillName = mingfang.name }
    end
    if not again then room:setPlayerMark(player, "tj053__mingfang_again-turn", to.id) end
  else
    if not player.dead then player:drawCards(1, mingfang.name) end
    for _, p in ipairs{ player, to } do
      if not p.dead and not p.chained then p:setChainState(true) end
    end
  end
end

-- ② 出牌阶段开始时
mingfang:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(mingfang.name) then return false end
    if player.phase == Player.Play then
      return table.find(player.room:getOtherPlayers(player, false), function(p) return player:canPindian(p) end)
    elseif player.phase == Player.Finish then
      local to = player.room:getPlayerById(player:getMark("tj053__mingfang_again-turn"))
      return to and not to.dead and player:canPindian(to)
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if player.phase == Player.Finish then
      local to = room:getPlayerById(player:getMark("tj053__mingfang_again-turn"))
      if room:askToSkillInvoke(player, { skill_name = mingfang.name, prompt = "#tj053__mingfang-again::" .. to.id }) then
        event:setCostData(self, { tos = { to }, again = true })
        return true
      end
      return false
    end
    local tos = room:askToChoosePlayers(player, {
      targets = table.filter(room:getOtherPlayers(player, false), function(p) return player:canPindian(p) end),
      min_num = 1,
      max_num = 1,
      skill_name = mingfang.name,
      prompt = "#tj053__mingfang-pindian",
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local dat = event:getCostData(self)
    if dat.again then player.room:setPlayerMark(player, "tj053__mingfang_again-turn", 0) end
    doPindian(player, dat.tos[1], dat.again)
  end,
})

-- AI：明置敌人的牌（体力最低的敌人优先，其受伤+1）；手里有 9 点以上的牌才主动拼点，找体力最低的敌人；再次拼点只对敌人
local function weakestEnemy(ai, ts)
  local best
  for _, p in ipairs(ts) do
    if ai:isEnemy(p) and (not best or p.hp < best.hp) then best = p end
  end
  return best
end
mingfang:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    if ai.data[2] == "#tj053__mingfang-pindian" and not table.find(ai.player:getCardIds("h"), function(id)
      return Fk:getCardById(id).number >= 9
    end) then
      return {}, 0
    end
    local to = weakestEnemy(ai, ai:getEnabledTargets())
    return to and { to } or {}, 1
  end,
})
mingfang:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local parts = ai.data[2]:split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})

return mingfang
