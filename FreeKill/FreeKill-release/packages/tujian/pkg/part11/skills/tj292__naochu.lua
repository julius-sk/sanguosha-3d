-- Unit: 飞熊军 (tj292__feixiongjun) / Skill: 挠楚 (tj292__naochu)  -- original
local S = require "packages.tujian.pkg.summon_util"

local naochu = fk.CreateSkill {
  name = "tj292__naochu",
}

Fk:loadTranslationTable{
  ["tj292__naochu"] = "挠楚",
  [":tj292__naochu"] = "每轮各限一次，①当其他角色获得或弃置另一名角色的牌时，你可以解除“游击”状态，若你位于他们的唯一最小路径之间，你可以取消之并获得这些牌；②当其他角色对另一名角色使用【杀】时，可以解除“游击”状态，若你位于他们的唯一最小路径之间，你可令此【杀】无效并获得此【杀】。",
  ["#tj292__naochu-move"] = "挠楚：%src 要获得或弃置 %dest 的牌，是否令飞熊军解除“游击”并（若位于两者之间）截下这些牌？",
  ["#tj292__naochu-slash"] = "挠楚：%src 对 %dest 使用【杀】，是否令飞熊军解除“游击”并（若位于两者之间）令此【杀】无效并获得之？",
}

local function ask(player, prompt)
  local owner = S.ownerOf(player) or player
  return owner.room:askToSkillInvoke(owner, { skill_name = naochu.name, prompt = prompt })
end

-- ① 其他角色获得或弃置另一名角色的牌时
naochu:addEffect(fk.BeforeCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    -- 游击中（引擎里算死亡）也能发动
    if not S.unitActive(player, naochu.name) or player:getMark("tj292__naochu1-round") ~= 0 then return false end
    for _, move in ipairs(data) do
      local who = move.proposer
      if move.moveReason == fk.ReasonPrey then who = move.to or who end
      if move.from and who and who ~= move.from and move.from ~= player and who ~= player and
        (move.moveReason == fk.ReasonDiscard or move.moveReason == fk.ReasonPrey) and
        table.find(move.moveInfo, function(info)
          return info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip
        end) then
        event:setCostData(self, { from = move.from, who = who })
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local dat = event:getCostData(self)
    return ask(player, "#tj292__naochu-move:" .. dat.who.id .. ":" .. dat.from.id)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    room:setPlayerMark(player, "tj292__naochu1-round", 1)
    S.setYouji(player, false)
    if not S.between(player, dat.who, dat.from) then return end
    local ids = {}
    for _, move in ipairs(data) do
      local who = move.proposer
      if move.moveReason == fk.ReasonPrey then who = move.to or who end
      if move.from == dat.from and who == dat.who and
        (move.moveReason == fk.ReasonDiscard or move.moveReason == fk.ReasonPrey) then
        for i = #move.moveInfo, 1, -1 do
          local info = move.moveInfo[i]
          if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
            table.insert(ids, info.cardId)
            table.remove(move.moveInfo, i)
          end
        end
      end
    end
    if #ids > 0 then
      room:obtainCard(player, ids, false, fk.ReasonPrey, player, naochu.name)
    end
  end,
})

-- ② 其他角色对另一名角色使用【杀】时
naochu:addEffect(fk.TargetSpecified, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return S.unitActive(player, naochu.name) and player:getMark("tj292__naochu2-round") == 0 and
      data.card.trueName == "slash" and target ~= player and data.to ~= player and data.to ~= target
  end,
  on_cost = function(self, event, target, player, data)
    return ask(player, "#tj292__naochu-slash:" .. target.id .. ":" .. data.to.id)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj292__naochu2-round", 1)
    S.setYouji(player, false)
    if not S.between(player, target, data.to) then return end
    data.use.nullifiedTargets = data.use.nullifiedTargets or {}
    table.insertIfNeed(data.use.nullifiedTargets, data.to)
    if room:getCardArea(data.card) == Card.Processing then
      room:obtainCard(player, data.card, true, fk.ReasonPrey, player, naochu.name)
    end
  end,
})

-- AI（问的是召唤者）：prompt 为「操作者:受害者」。受害者是友方、操作者是敌人，且飞熊军确实位于两人的唯一最短路径之间时才发动
-- （否则只会白白解除“游击”并用掉本轮次数）。
naochu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local parts = ai.data[2]:split(":")
    local who, victim = ai.room:getPlayerById(tonumber(parts[2]) or 0), ai.room:getPlayerById(tonumber(parts[3]) or 0)
    if not (who and victim and ai:isEnemy(who) and ai:isFriend(victim)) then return false end
    return table.find(ai.room.players, function(u)
      return u:getMark(S.OWNER) == ai.player.id and u:hasSkill(self.skill_name, false, true) and S.between(u, who, victim)
    end) ~= nil
  end,
})

return naochu
