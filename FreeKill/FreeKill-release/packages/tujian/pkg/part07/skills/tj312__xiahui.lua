-- General: 董白 (tj312__dongbai) / Skill: 黠慧
-- original；明置（shown）使用公共机制：卡牌标记 @@tj_shown-inhand（见 pkg/cards/skills/tj_shown.lua）
local xiahui = fk.CreateSkill {
  name = "tj312__xiahui",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj312__xiahui"] = "黠慧",
  [":tj312__xiahui"] = "锁定技，①黑色牌不计入你的手牌上限；②当其他角色获得你的黑色牌后明置之，当其于摸牌阶段以外获得牌时明置这些牌；③其他角色不能使用或打出明置的牌。",
  ["@@tj_shown-inhand"] = "明置",
  ["@@tj312__xiahui_victim"] = "黠慧",
}

local MARK = "@@tj_shown-inhand"

xiahui:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return player:hasSkill(xiahui.name) and card.color == Card.Black
  end,
})

---@param data MoveCardsData[]
---@return table<ServerPlayer, integer[]>?
local function xiahuiShow(player, data)
  local ret, any = {}, false
  for _, move in ipairs(data) do
    local to = move.to
    if to and to ~= player and not to.dead and move.toArea == Card.PlayerHand then
      for _, info in ipairs(move.moveInfo) do
        local show = false
        if move.from == player and (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
          Fk:getCardById(info.cardId).color == Card.Black then
          show = true
        elseif to:getMark("@@tj312__xiahui_victim") > 0 and to.phase ~= Player.Draw then
          show = true
        end
        if show and table.contains(to:getCardIds("h"), info.cardId) then
          ret[to] = ret[to] or {}
          table.insertIfNeed(ret[to], info.cardId)
          any = true
        end
      end
    end
  end
  return any and ret or nil
end

xiahui:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xiahui.name) and xiahuiShow(player, data) ~= nil
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local map = xiahuiShow(player, data)
    if not map then return end
    for to, ids in pairs(map) do
      room:setPlayerMark(to, "@@tj312__xiahui_victim", 1)
      for _, id in ipairs(ids) do
        room:setCardMark(Fk:getCardById(id), MARK, 1)
      end
      to:showCards(ids)
    end
  end,
})

-- ③ 其他角色（技能拥有者以外的角色）不能使用或打出明置的牌；只在场上有存活的黠慧拥有者时生效
local function banned(player, card)
  if not card then return false end
  if not table.find(Fk:currentRoom().alive_players, function(p)
    return p ~= player and p:hasSkill(xiahui.name)
  end) then return false end
  local ids = Card:getIdList(card)
  return #ids > 0 and table.find(ids, function(id)
    return Fk:getCardById(id):getMark(MARK) > 0
  end) ~= nil
end

xiahui:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return banned(player, card)
  end,
  prohibit_response = function(self, player, card)
    return banned(player, card)
  end,
})

return xiahui
