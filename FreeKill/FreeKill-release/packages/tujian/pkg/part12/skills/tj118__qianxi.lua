-- General: 界马岱 (tj118__jiemadai) / Skill: 潜袭
-- adapted from tenyear/pkg/tenyear_ex/skills/qianxi.lua (FreeKill community package, GPL-3.0)；第 2、3 项 original
-- 判断（待用户确认）：
--   * 1、2、3 三项全部生效（不是三选一）；「距离为1的角色」指距离为 1 的其他角色，必须选；
--   * 第 2 项立即获得其装备区里所有与弃置牌颜色相同的装备；
--   * 第 3 项和「回复体力后摸两张牌」都只在本回合有效；第 3 项判定和防止伤害合并为一次询问后再问一次是否防止。
local qianxi = fk.CreateSkill {
  name = "tj118__qianxi",
}

Fk:loadTranslationTable{
  ["tj118__qianxi"] = "潜袭",
  [":tj118__qianxi"] = "回合开始时，你可以摸一张牌，然后弃置一张牌，若如此做，你选择一名距离为1的角色，该角色于本回合回复体力后，你摸两张牌。1.本回合其不能使用或打出与你弃置牌颜色相同的手牌，2.你获得其装备区里与弃置牌颜色相同的装备；3.你使用【杀】对其造成伤害时，你可以进行判定，若结果不为弃置牌的花色，你可以防止此伤害，然后其减一点体力上限。",

  ["#tj118__qianxi-choose"] = "潜袭：选择距离为1的一名角色，本回合其不能使用或打出%arg手牌，你获得其%arg装备",
  ["@tj118__qianxi-turn"] = "潜袭",
  ["#tj118__qianxi-judge"] = "潜袭：你可以判定，若结果不为%arg，你可以防止对 %dest 的伤害并令其减1点体力上限",
  ["#tj118__qianxi-prevent"] = "潜袭：是否防止对 %dest 的伤害，改为令其减1点体力上限？",
}

-- 马岱身上：tj118__qianxi-turn = { [to_id] = { color, suit } }
qianxi:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qianxi.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, qianxi.name)
    if player.dead then return end
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = qianxi.name,
      cancelable = false,
      skip = true,
    })
    if #card == 0 then return end
    local c = Fk:getCardById(card[1])
    local color, suit = c:getColorString(), c.suit
    room:throwCard(card, qianxi.name, player, player)
    if player.dead then return end
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return player:distanceTo(p) == 1
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj118__qianxi-choose:::" .. color,
      skill_name = qianxi.name,
      cancelable = false,
    })[1]
    if c.color ~= Card.NoColor then
      room:addTableMarkIfNeed(to, "@tj118__qianxi-turn", color)
    end
    local mark = table.simpleClone(player:getTableMark("tj118__qianxi-turn"))
    mark[tostring(to.id)] = { color, suit }
    room:setPlayerMark(player, "tj118__qianxi-turn", mark)
    -- 2. 获得其装备区里同色的装备
    if c.color ~= Card.NoColor then
      local equips = table.filter(to:getCardIds("e"), function(id)
        return Fk:getCardById(id):getColorString() == color
      end)
      if #equips > 0 then
        room:obtainCard(player, equips, true, fk.ReasonPrey, player, qianxi.name)
      end
    end
  end,
})

qianxi:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if card and card.color ~= Card.NoColor and table.contains(player:getTableMark("@tj118__qianxi-turn"), card:getColorString()) then
      local cards = card:isVirtual() and card.subcards or { card.id }
      return #cards > 0 and table.find(cards, function(id) return table.contains(player:getCardIds("h"), id) end)
    end
  end,
  prohibit_response = function(self, player, card)
    if card and card.color ~= Card.NoColor and table.contains(player:getTableMark("@tj118__qianxi-turn"), card:getColorString()) then
      local cards = card:isVirtual() and card.subcards or { card.id }
      return #cards > 0 and table.find(cards, function(id) return table.contains(player:getCardIds("h"), id) end)
    end
  end,
})

qianxi:addEffect(fk.HpRecover, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and player:getTableMark("tj118__qianxi-turn")[tostring(target.id)] ~= nil
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, qianxi.name)
  end,
})

qianxi:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.card and data.card.trueName == "slash" and data.to and not data.to.dead and
      player:getTableMark("tj118__qianxi-turn")[tostring(data.to.id)] ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local info = player:getTableMark("tj118__qianxi-turn")[tostring(data.to.id)]
    local suit = Fk:translate(Card.getSuitString({ suit = info[2] }, true))
    if player.room:askToSkillInvoke(player, {
        skill_name = qianxi.name,
        prompt = "#tj118__qianxi-judge::" .. data.to.id .. ":" .. suit,
      }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local info = player:getTableMark("tj118__qianxi-turn")[tostring(data.to.id)]
    local judge = {
      who = player,
      reason = qianxi.name,
      pattern = ".|.|^" .. Card.getSuitString({ suit = info[2] }),
    }
    room:judge(judge)
    if judge.card and judge.card.suit ~= info[2] and not data.to.dead and
      room:askToSkillInvoke(player, { skill_name = qianxi.name, prompt = "#tj118__qianxi-prevent::" .. data.to.id }) then
      local to = data.to
      data:preventDamage()
      room:changeMaxHp(to, -1)
    end
  end,
})

-- AI：
--   * 发动：距离为 1 的其他角色里有敌人才发动（之后必须选一名距离为 1 的角色）。
--   * 弃牌：从最不值钱的三张里挑与相邻敌人装备同色最多的一张（第 2 项能拿走这些装备）。
--   * 选人：敌人优先（同色装备多的优先）；没有敌人时选同色装备最少的友方。
--   * 杀造成伤害时判定 / 防止：只对敌人、伤害为 1、其体力满且不会因此濒死时，改为减体力上限（等于掉血还永久减上限）。
local function adjacentEnemies(ai)
  return table.filter(ai.room:getOtherPlayers(ai.player, false), function(p)
    return ai.player:distanceTo(p) == 1 and ai:isEnemy(p)
  end)
end

local function colorEquips(p, color)
  return #table.filter(p:getCardIds("e"), function(id) return Fk:getCardById(id):getColorString() == color end)
end

qianxi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2] or ""
    if prompt:startsWith("#tj118__qianxi-judge") or prompt:startsWith("#tj118__qianxi-prevent") then
      local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.Damage, true)
      local data = e and e.data
      if not (data and data.to and ai:isEnemy(data.to)) then return false end
      local to = data.to
      return data.damage == 1 and to.hp == to.maxHp and to.hp > 1
    end
    return #adjacentEnemies(ai) > 0
  end,
})

qianxi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    local enemies = adjacentEnemies(ai)
    local best, best_n = cards[1], 0
    for i = 1, math.min(3, #cards) do
      local color = Fk:getCardById(cards[i]):getColorString()
      local n = 0
      for _, p in ipairs(enemies) do n = math.max(n, colorEquips(p, color)) end
      if n > best_n then best, best_n = cards[i], n end
    end
    return { best }, 0
  end,
})

qianxi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local color = (ai.data[2] or ""):split(":")[4] or ""
    local best, best_v
    for _, p in ipairs(ai:getEnabledTargets()) do
      local n = colorEquips(p, color)
      local v = ai:isEnemy(p) and (100 + n) or -n
      if not best_v or v > best_v then best, best_v = p, v end
    end
    if not best then return {}, 0 end
    return { best }, 1
  end,
})

return qianxi
