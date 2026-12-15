-- General: 谋胡烈 (tj075__mouhulie) / Skill: 传舆 (tj075__chuanyu)
-- adapted from tenyear/pkg/tenyear_mou/skills/chuanyu.lua (FreeKill community package, GPL-3.0)
local tj075__chuanyu = fk.CreateSkill{
  name = "tj075__chuanyu",
}

Fk:loadTranslationTable{
  ["tj075__chuanyu"] = "传舆",
  [":tj075__chuanyu"] = "每轮开始时，你可以交给一名角色一张牌，称为“舆”。当“舆”因使用进入弃牌堆时，你可将其交给本轮未获得过“舆”的一名角色。每轮结束时，你可令本轮所有获得过“舆”的角色依次视为对你指定的一名角色使用一张无距离限制的【杀】，然后弃置所有“舆”。",

  ["@@tj075__chuanyu-inhand-round"] = "舆",
  ["#tj075__chuanyu-give"] = "传舆：将一张牌标记为“舆”交给一名角色",
  ["#tj075__chuanyu-choose"] = "传舆：你可以将“舆”%arg交给一名角色",
  ["#tj075__chuanyu-slash"] = "传舆：你可以选择一名角色，所有本轮获得过“舆”的角色视为对其使用【杀】！",

}

tj075__chuanyu:addEffect(fk.RoundStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj075__chuanyu.name) and
      not player:isNude() and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to, card = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      skill_name = tj075__chuanyu.name,
      prompt = "#tj075__chuanyu-give",
      cancelable = true,
    })
    if #to > 0 and #card > 0 then
      event:setCostData(self, {tos = to, card = card})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local card = Fk:getCardById(event:getCostData(self).card[1])
    room:setPlayerMark(player, "tj075__chuanyu_card-round", card.id)
    room:addTableMark(player, "tj075__chuanyu-round", to.id)
    if to ~= player then
      room:moveCardTo(card, Card.PlayerHand, to, fk.ReasonGive, tj075__chuanyu.name, nil, false, player)
    else
      room:setCardMark(card, "@@tj075__chuanyu-inhand-round", 1)
    end
  end,
})

tj075__chuanyu:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(tj075__chuanyu.name) and player:getMark("tj075__chuanyu_card-round") ~= 0 and
      table.find(player.room.alive_players, function (p)
        return not table.contains(player:getTableMark("tj075__chuanyu-round"), p.id)
      end) then
      local id = player:getMark("tj075__chuanyu_card-round")
      if not table.contains(player.room.discard_pile, id) then return false end
      for _, move in ipairs(data) do
        if move.moveReason == fk.ReasonUse and move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if info.cardId == id then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
      return not table.contains(player:getTableMark("tj075__chuanyu-round"), p.id)
    end)
    local card = Fk:getCardById(player:getMark("tj075__chuanyu_card-round"))
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj075__chuanyu-choose:::" .. card:toLogString(),
      skill_name = tj075__chuanyu.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addTableMark(player, "tj075__chuanyu-round", to.id)
    room:moveCardTo(player:getMark("tj075__chuanyu_card-round"), Card.PlayerHand, to, fk.ReasonGive, tj075__chuanyu.name, nil, true, player)
  end,

  can_refresh = function (self, event, target, player, data)
    return not player.dead and player:getMark("tj075__chuanyu_card-round") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local id = player:getMark("tj075__chuanyu_card-round")
    if room:getCardArea(id) == Card.PlayerHand then
      room:setCardMark(Fk:getCardById(id), "@@tj075__chuanyu-inhand-round", 1)
    end
  end,
})

tj075__chuanyu:addEffect(fk.RoundEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj075__chuanyu.name) and
      table.find(player:getTableMark("tj075__chuanyu-round"), function (id)
        return not player.room:getPlayerById(id).dead
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj075__chuanyu-slash",
      skill_name = tj075__chuanyu.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local id = player:getMark("tj075__chuanyu_card-round")
    local targets = table.map(player:getTableMark("tj075__chuanyu-round"), Util.Id2PlayerMapper)
    targets = table.filter(targets, function (p)
      return not p.dead
    end)
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if to.dead then break end
      if not p.dead and p ~= to then
        room:useVirtualCard("slash", nil, p, to, tj075__chuanyu.name)
      end
    end
    if room:getCardOwner(id) ~= nil and
      table.contains({Card.PlayerHand, Card.PlayerEquip, Card.PlayerJudge}, room:getCardArea(id)) then
      room:throwCard(id, tj075__chuanyu.name, room:getCardOwner(id))
    end
  end,
})

-- AI：轮开始把最不值钱的牌交给队友（没有队友就给自己）；“舆”只传给己方；轮末令获得过“舆”的角色杀敌人。
local function chuanyuGivePlan(ai)
  if ai.mem.tj075_give ~= nil then return ai.mem.tj075_give end
  local cards = ai:getEnabledCards()
  ai:sortCards(cards, "keep_value")
  local to
  for _, p in ipairs(ai:getEnabledTargets()) do
    if p ~= ai.player and ai:isFriend(p) then to = p break end
  end
  to = to or (table.contains(ai:getEnabledTargets(), ai.player) and ai.player) or nil
  ai.mem.tj075_give = (to and #cards > 0) and { to, { cards[1] } } or false
  return ai.mem.tj075_give
end
tj075__chuanyu:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = chuanyuGivePlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = chuanyuGivePlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})
tj075__chuanyu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local prompt = ai.data[2] or ""
    local targets = ai:getEnabledTargets()
    if prompt:startsWith("#tj075__chuanyu-choose") then
      for _, p in ipairs(targets) do
        if p ~= ai.player and ai:isFriend(p) then return { p }, 1 end
      end
      if table.contains(targets, ai.player) then return { ai.player }, 1 end
      return {}, 0
    end
    -- 轮末：所有获得过“舆”的存活角色（不含目标本人）各视为对目标使用一张杀
    local users = table.map(ai.player:getTableMark("tj075__chuanyu-round"), Util.Id2PlayerMapper)
    local slash = Fk:cloneCard("slash")
    slash.skillName = self.skill_name
    local best, best_val = nil, 0
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          for _, u in ipairs(users) do
            if u ~= p and not u.dead then logic:useCard { from = u, tos = { p }, card = slash } end
          end
        end)
        if v > best_val then best, best_val = p, v end
      end
    end
    if best then return { best }, best_val end
    return {}, 0
  end,
})

return tj075__chuanyu
