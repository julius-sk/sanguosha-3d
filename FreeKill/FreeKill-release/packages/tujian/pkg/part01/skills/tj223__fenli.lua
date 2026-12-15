-- General: tj223__jiezhuranzhuhuan (界朱然朱桓)  Skill: tj223__fenli (奋励)
-- adapted from tenyear/pkg/tenyear_ex/skills/fenli.lua (GPL-3.0)
local fenli = fk.CreateSkill {
  name = "tj223__fenli",
}

Fk:loadTranslationTable{
  ["tj223__fenli"] = "奋励",
  [":tj223__fenli"] = "若你的手牌数/体力值/装备区里的牌数（装备区里须有牌）为全场最大或最小，你可以跳过判定阶段/出牌阶段/弃牌阶段。回合结束时，你可以将X点雷电伤害随机分配给X名其他角色（X为你本回合跳过的阶段数），然后你随机装备弃牌堆或牌堆中的一张装备牌。",

  ["#tj223__fenli-invoke"] = "奋励：你可以跳过%arg",
  ["#tj223__fenli-damage"] = "奋励：你可以将%arg点雷电伤害随机分配给其他角色，然后随机装备一张装备牌",
  ["@tj223__fenli-turn"] = "奋励",
}

-- is `func(player)` the largest or the smallest value among all living players (ties allowed)?
local function extreme(player, func)
  local others = player.room:getOtherPlayers(player, false)
  local v = func(player)
  return table.every(others, function(p) return func(p) <= v end) or
    table.every(others, function(p) return func(p) >= v end)
end

fenli:addEffect(fk.EventPhaseChanging, {
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(fenli.name) and not data.skipped then
      if data.phase == Player.Judge then
        return extreme(player, function(p) return p:getHandcardNum() end)
      elseif data.phase == Player.Play then
        return extreme(player, function(p) return p.hp end)
      elseif data.phase == Player.Discard and #player:getCardIds("e") > 0 then
        return extreme(player, function(p) return #p:getCardIds("e") end)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local phase = "phase_judge"
    if data.phase == Player.Play then
      phase = "phase_play"
    elseif data.phase == Player.Discard then
      phase = "phase_discard"
    end
    return player.room:askToSkillInvoke(player, {
      skill_name = fenli.name,
      prompt = "#tj223__fenli-invoke:::"..phase,
    })
  end,
  on_use = function(self, event, target, player, data)
    data.skipped = true
  end,
})

-- X counts every phase the player skipped this turn, whatever the reason
fenli:addEffect(fk.EventPhaseSkipped, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(fenli.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj223__fenli-turn", 1)
  end,
})

local function skippedCount(player)
  return player:getMark("@tj223__fenli-turn")
end

fenli:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fenli.name) and skippedCount(player) > 0 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local n = skippedCount(player)
    if player.room:askToSkillInvoke(player, {
      skill_name = fenli.name,
      prompt = "#tj223__fenli-damage:::"..n,
    }) then
      event:setCostData(self, {choice = n})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).choice
    -- X points to X random other players, 1 point each (fewer players than X: everybody gets 1)
    local tos = table.random(room:getOtherPlayers(player, false), n)
    room:sortByAction(tos)
    for _, p in ipairs(tos) do
      if not p.dead then
        room:damage{
          from = (not player.dead) and player or nil,
          to = p,
          damage = 1,
          damageType = fk.ThunderDamage,
          skillName = fenli.name,
        }
      end
    end
    if player.dead then return end
    local ids = table.filter(table.connect(room.draw_pile, room.discard_pile), function(id)
      local c = Fk:getCardById(id)
      return c.type == Card.TypeEquip and player:canUseTo(c, player)
    end)
    if #ids == 0 then return end
    room:useCard{
      from = player,
      tos = {player},
      card = Fk:getCardById(table.random(ids)),
    }
  end,
})

-- AI. Skipping judge / discard phases is free; the play phase only with at most 1 hand card.
-- The random thunder damage (plus a free equip) is fired unless, averaged over the other players,
-- it clearly hurts my side.
fenli:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2] or ""
    local player = ai.player
    if prompt:startsWith("#tj223__fenli-invoke") then
      if prompt:find("phase_play") then return player:getHandcardNum() <= 1 end
      return true
    end
    local others = ai.room:getOtherPlayers(player, false)
    if #others == 0 then return false end
    local sum = 0
    for _, p in ipairs(others) do
      sum = sum + ai:getBenefitOfEvents(function(logic)
        logic:damage { from = player, to = p, damage = 1, damageType = fk.ThunderDamage, skillName = self.skill_name }
      end)
    end
    return sum / #others > -20
  end,
})

return fenli
