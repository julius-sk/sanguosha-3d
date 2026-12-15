-- General: 界步练师 (tj215__jiebulianshi)
-- Skill: 安恤 (tj215__anxu)
-- adapted from tenyear/pkg/tenyear_ex/skills/anxu.lua (GPL-3.0)
local anxu = fk.CreateSkill {
  name = "tj215__anxu",
}

Fk:loadTranslationTable{
  ["tj215__anxu"] = "安恤",
  [":tj215__anxu"] = "每回合限一次，出牌阶段或当你一次性失去至少两张牌时，你可以选择两名手牌数不同的其他角色，令其中手牌少的角色获得手牌多的角色一张手牌并展示之，若此牌不为♠，你摸一张牌；若这两名角色手牌数相等且当前体力值相等，你回复1点体力。",

  ["#tj215__anxu"] = "安恤：选择两名手牌数不同的其他角色，手牌少的角色获得手牌多的角色一张手牌",
}

---@param room Room
---@param player ServerPlayer
---@param tos ServerPlayer[]
local function doAnxu(room, player, tos)
  local from, to = tos[1], tos[2]
  if from:getHandcardNum() > to:getHandcardNum() then
    from, to = to, from
  end
  if from.dead or to.dead or to:isKongcheng() then return end
  local card = room:askToChooseCard(from, {
    target = to,
    flag = "h",
    skill_name = anxu.name,
  })
  if not card then return end
  room:obtainCard(from, card, true, fk.ReasonPrey, from, anxu.name)
  if not from.dead and table.contains(from:getCardIds("h"), card) then
    from:showCards(card)
  end
  if Fk:getCardById(card).suit ~= Card.Spade and not player.dead then
    player:drawCards(1, anxu.name)
  end
  if from:getHandcardNum() == to:getHandcardNum() and from.hp == to.hp and
    player:isWounded() and not player.dead then
    room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = anxu.name,
    }
  end
end

anxu:addEffect("active", {
  anim_type = "control",
  prompt = "#tj215__anxu",
  card_num = 0,
  target_num = 2,
  can_use = function(self, player)
    return player:usedSkillTimes(anxu.name, Player.HistoryTurn) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected > 1 or to_select == player then return end
    if #selected == 0 then
      return true
    elseif #selected == 1 then
      return to_select:getHandcardNum() ~= selected[1]:getHandcardNum()
    end
  end,
  on_use = function(self, room, effect)
    doAnxu(room, effect.from, effect.tos)
  end,
})

-- also usable when you lose at least two cards at once (shares the once-per-turn limit)
anxu:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(anxu.name) or player:usedSkillTimes(anxu.name, Player.HistoryTurn) > 0 then return false end
    local n = 0
    for _, move in ipairs(data) do
      if move.from == player and not (move.to == player and (move.toArea == Card.PlayerHand or move.toArea == Card.PlayerEquip)) then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
            n = n + 1
          end
        end
      end
    end
    if n < 2 then return false end
    local others = player.room:getOtherPlayers(player, false)
    return table.find(others, function (p)
      return table.find(others, function (q)
        return p:getHandcardNum() ~= q:getHandcardNum()
      end) ~= nil
    end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = anxu.name,
      prompt = "#tj215__anxu",
      cancelable = true,
      skip = true,
    })
    if success and dat and #dat.targets == 2 then
      event:setCostData(self, { tos = dat.targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    doAnxu(player.room, player, table.simpleClone(event:getCostData(self).tos))
  end,
})

-- AI：手牌少的友方拿手牌多的敌人一张牌最好；两名敌人互相拿（我仍大概率摸一张）次之；绝不让敌人拿友方的牌
anxu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local others = ai.room:getOtherPlayers(ai.player, false)
    local best, best_val = nil, 0
    for _, a in ipairs(others) do
      for _, b in ipairs(others) do
        if a:getHandcardNum() < b:getHandcardNum() then -- a 拿 b
          local v = 0
          if ai:isFriend(a) and ai:isEnemy(b) then v = 100
          elseif ai:isEnemy(a) and ai:isEnemy(b) then v = 20
          elseif ai:isFriend(a) and ai:isFriend(b) and b:getHandcardNum() > 4 then v = 15 end
          v = v + b:getHandcardNum()
          if v > best_val and v > 10 then best, best_val = { a, b }, v end
        end
      end
    end
    if best then return { {}, best }, best_val end
  end,
})

return anxu
