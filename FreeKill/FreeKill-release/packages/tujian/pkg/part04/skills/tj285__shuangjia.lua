-- General: 乐蔡文姬 (tj285__lecaiwenji)
-- Skill: 霜笳 (tj285__shuangjia)
-- adapted from tenyear/pkg/tenyear_huicui/skills/shuangjia.lua

local shuangjia = fk.CreateSkill{
  name = "tj285__shuangjia",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj285__shuangjia"] = "霜笳",
  [":tj285__shuangjia"] = "锁定技，游戏开始时，你的初始手牌增加“胡笳”标记且不计入手牌上限。你每拥有一张“胡笳”，其他角色计算与你距离+1（最多+5）。回合开始时，若你手中没有“胡笳”牌，则本回合摸牌阶段获得的牌增加“胡笳”标记。",

  ["@@tj285__shuangjia-inhand"] = "胡笳",
  ["@tj285__shuangjia"] = "胡笳",
}

-- player mark "tj285__shuangjia" = id list of "胡笳" cards (also read by tj285__beifen)
local record = "tj285__shuangjia"
local card_mark = "@@tj285__shuangjia-inhand"

---@param player ServerPlayer
---@param ids integer[]
local function addHujia(player, ids)
  local room = player.room
  local mark = player:getTableMark(record)
  for _, id in ipairs(ids) do
    table.insertIfNeed(mark, id)
    room:setCardMark(Fk:getCardById(id), card_mark, 1)
  end
  room:setPlayerMark(player, record, mark)
  room:setPlayerMark(player, "@tj285__shuangjia", #mark)
end

shuangjia:addLoseEffect(function(self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "@tj285__shuangjia", 0)
  room:setPlayerMark(player, record, 0)
  for _, id in ipairs(player:getCardIds("h")) do
    room:setCardMark(Fk:getCardById(id), card_mark, 0)
  end
end)

shuangjia:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shuangjia.name) and not player:isKongcheng()
  end,
  on_use = function(self, event, target, player, data)
    addHujia(player, player:getCardIds("h"))
  end,
})

shuangjia:addEffect(fk.TurnStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shuangjia.name) and
      not table.find(player:getCardIds("h"), function(id)
        return Fk:getCardById(id):getMark(card_mark) > 0
      end)
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "tj285__shuangjia_draw-turn", 1)
  end,
})

-- cards drawn in the draw phase become "胡笳" this turn
shuangjia:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player:getMark("tj285__shuangjia_draw-turn") > 0 and player.phase == Player.Draw then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand and move.skillName == "phase_draw" then
          return true
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local ids = {}
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand and move.skillName == "phase_draw" then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(player:getCardIds("h"), info.cardId) then
            table.insert(ids, info.cardId)
          end
        end
      end
    end
    addHujia(player, ids)
  end,
})

-- prune lost "胡笳" (late, so that tj285__beifen can still see what was lost)
shuangjia:addEffect(fk.AfterCardsMove, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return #player:getTableMark(record) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local hand = player:getCardIds("h")
    local mark = table.filter(player:getTableMark(record), function(id)
      return table.contains(hand, id)
    end)
    for _, id in ipairs(mark) do
      local card = Fk:getCardById(id)
      if card:getMark(card_mark) == 0 then
        room:setCardMark(card, card_mark, 1)
      end
    end
    if #mark ~= #player:getTableMark(record) then
      room:setPlayerMark(player, record, #mark > 0 and mark or 0)
    end
    if player:getMark("@tj285__shuangjia") ~= #mark then
      room:setPlayerMark(player, "@tj285__shuangjia", #mark)
    end
  end,
})

shuangjia:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return card:getMark(card_mark) > 0
  end,
})

shuangjia:addEffect("distance", {
  correct_func = function(self, from, to)
    if to:hasSkill(shuangjia.name) then
      return math.min(to:getMark("@tj285__shuangjia"), 5)
    end
  end,
})

return shuangjia
