-- General: 星袁术 (tj291__xingyuanshu) / Skill: 伪帝 (tj291__weidi)
-- 图鉴原创；分发主动技的写法参考 shzl/pkg/wind/skills/huangtian.lua
local weidi = fk.CreateSkill {
  name = "tj291__weidi",
  tags = { Skill.Lord },
  attached_skill_name = "tj291__weidi&",
}

Fk:loadTranslationTable{
  ["tj291__weidi"] = "伪帝",
  [":tj291__weidi"] = "主公技，其他群势力角色的出牌阶段，其可以交给你一张装备牌，然后你可令其视为使用一张不计次数的未以此法使用过的基本牌。你于弃牌阶段弃置的牌可以交给任意名其他群雄角色各一张。",

  ["#tj291__weidi-give"] = "伪帝：你可以将弃置的牌交给其他群势力角色各一张",
}

-- 你于弃牌阶段弃置的牌可以交给任意名其他群雄角色各一张
weidi:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(weidi.name) or player.phase ~= Player.Discard then return end
    local room = player.room
    if not table.find(room:getOtherPlayers(player, false), function(p) return p.kingdom == "qun" end) then return end
    for _, move in ipairs(data) do
      if move.from == player and move.moveReason == fk.ReasonDiscard and move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if room:getCardArea(info.cardId) == Card.DiscardPile then return true end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = {}
    for _, move in ipairs(data) do
      if move.from == player and move.moveReason == fk.ReasonDiscard and move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if room:getCardArea(info.cardId) == Card.DiscardPile then table.insertIfNeed(ids, info.cardId) end
        end
      end
    end
    local targets = table.filter(room:getOtherPlayers(player, false), function(p) return p.kingdom == "qun" end)
    while #ids > 0 and #targets > 0 and not player.dead do
      local tos, cards = room:askToChooseCardsAndPlayers(player, {
        min_num = 1, max_num = 1, min_card_num = 1, max_card_num = 1,
        targets = targets,
        pattern = tostring(Exppattern{ id = ids }),
        expand_pile = ids,
        skill_name = weidi.name,
        prompt = "#tj291__weidi-give",
        cancelable = true,
      })
      if #tos == 0 or #cards == 0 then break end
      table.removeOne(ids, cards[1])
      table.removeOne(targets, tos[1])
      room:obtainCard(tos[1], cards[1], true, fk.ReasonGive, player, weidi.name)
    end
  end,
})

weidi:addAcquireEffect(function(self, player)
  local room = player.room
  for _, p in ipairs(room:getOtherPlayers(player, false)) do
    room:handleAddLoseSkills(p, "tj291__weidi&", nil, false, true)
  end
end)

-- AI：队友交装备时允许其视为用基本牌；弃牌阶段弃掉的牌交给群势力队友
local function weidiPlan(ai)
  if ai.mem.tj291__weidi ~= nil then return ai.mem.tj291__weidi end
  local res = false
  local cards = ai:getEnabledCards()
  ai:sortCards(cards, "keep_value", true)
  if #cards > 0 then
    for _, t in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(t) then res = { t, { cards[1] } } break end
    end
  end
  ai.mem.tj291__weidi = res
  return res
end
weidi:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local r = weidiPlan(ai)
    if not r then return nil, 0 end
    return r[2], 1
  end,
  choose_players = function(self, ai)
    local r = weidiPlan(ai)
    if not r then return nil, 0 end
    return { r[1] }, 1
  end,
})
weidi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local id = tonumber(ai.data[2]:split(":")[3] or "")
    local to = id and ai.room:getPlayerById(id)
    return to ~= nil and ai:isFriend(to)
  end,
})

return weidi
