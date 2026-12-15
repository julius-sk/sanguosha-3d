-- General: 谋大乔 (tj194__moudaqiao)
-- Skill: 流离 (tj194__liuli)
-- adapted from mobile/pkg/mobile_mougong/skills/liuli.lua (GPL-3.0)
local liuli = fk.CreateSkill {
  name = "tj194__liuli",
}

Fk:loadTranslationTable{
  ["tj194__liuli"] = "流离",
  [":tj194__liuli"] = "当你成为其他角色使用伤害牌的目标时，你可以弃置一张牌，将此伤害牌转移给你攻击范围内的另一名不为此牌目标的其他角色。每回合限一次，若你弃置的牌为♥牌，你可以令一名不为此伤害牌使用者的其他角色获得“流离”标记（若场上已有此标记则改为转移给其）。拥有“流离”标记的角色的回合开始时，其执行一个额外的出牌阶段并移去此标记。",

  ["#tj194__liuli-target"] = "流离：你可以弃置一张牌，将%arg的目标转移给攻击范围内的一名其他角色",
  ["#tj194__liuli-choose"] = "流离：你可以令一名不为 %src 的其他角色获得“流离”标记（场上已有的标记将转移给其）",
  ["@@tj194__liuli_mark"] = "流离",
}

---@param player ServerPlayer
---@param data AimData
local function getLiuliTargets(player, data)
  local current = data.use.tos or {}
  return table.filter(player.room.alive_players, function (p)
    return p ~= player and p ~= data.from and player:inMyAttackRange(p) and
      not table.contains(current, p) and not data.from:isProhibited(p, data.card)
  end)
end

liuli:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(liuli.name) and not data.cancelled and
      data.from and data.from ~= player and data.card.is_damage_card and
      not player:isNude() and #getLiuliTargets(player, data) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = getLiuliTargets(player, data)
    if #targets == 0 then return false end
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_num = 1,
      max_num = 1,
      min_card_num = 1,
      max_card_num = 1,
      targets = targets,
      pattern = ".",
      skill_name = liuli.name,
      prompt = "#tj194__liuli-target:::" .. data.card:toLogString(),
      cancelable = true,
      will_throw = true,
    })
    if tos and cards and #tos > 0 and #cards > 0 then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local to = dat.tos[1]
    local heart = Fk:getCardById(dat.cards[1]).suit == Card.Heart
    room:throwCard(dat.cards, liuli.name, player, player)
    if data:cancelCurrentTarget() then
      data:addTarget(to)
    end
    if heart and not player.dead and player:getMark("tj194__liuli_given-turn") == 0 then
      local targets = table.filter(room.alive_players, function (p)
        return p ~= player and p ~= data.from and p:getMark("@@tj194__liuli_mark") == 0
      end)
      if #targets == 0 then return end
      local tar = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj194__liuli-choose:" .. data.from.id,
        skill_name = liuli.name,
        cancelable = true,
      })
      if #tar > 0 then
        room:setPlayerMark(player, "tj194__liuli_given-turn", 1)
        for _, p in ipairs(room.alive_players) do
          if p:getMark("@@tj194__liuli_mark") ~= 0 then
            room:setPlayerMark(p, "@@tj194__liuli_mark", 0)
          end
        end
        room:setPlayerMark(tar[1], "@@tj194__liuli_mark", 1)
      end
    end
  end,
})

liuli:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj194__liuli_mark") ~= 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj194__liuli_mark", 0)
    player:gainAnExtraPhase(Player.Play, liuli.name)
  end,
})

-- AI：攻击范围内有敌人才流离：转给体力最少的敌人，弃最不值钱的牌（不弃【桃】；最便宜的两张里有♥就弃♥）。
-- “流离”标记（额外出牌阶段）给手牌最多的队友。
local function liuliPlan(ai)
  if ai.mem.tj194_liuli ~= nil then return ai.mem.tj194_liuli end
  local plan, to = false, nil
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isEnemy(p) and (not to or p.hp < to.hp) then to = p end
  end
  local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
  if to and #cards > 0 then
    ai:sortCards(cards, "keep_value")
    local pick = cards[1]
    if cards[2] and Fk:getCardById(pick).suit ~= Card.Heart and Fk:getCardById(cards[2]).suit == Card.Heart then
      pick = cards[2]
    end
    plan = { to, pick }
  end
  ai.mem.tj194_liuli = plan
  return plan
end
liuli:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = liuliPlan(ai)
    if not plan then return nil, 0 end
    return { plan[2] }, 1
  end,
  choose_players = function(self, ai)
    local plan = liuliPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})
liuli:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return liuli
