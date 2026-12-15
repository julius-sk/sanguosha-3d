-- General: tj227__cenhun (岑昏)  Skill: 兴功
-- adapted from tenyear/pkg/tenyear_other/skills/xinggong.lua (FreeKill community package, GPL-3.0)
-- 与官方的差别：代价是减1点体力上限；获得本回合进入弃牌堆的所有「牌名带有食物」的牌；
-- 之后直到你的下个回合开始，可以将一张食物牌当另一种食物（非装备）牌使用（附带技能 tj227__xinggong_viewas&）。
-- 食物的判定见 tj227__baoshi.lua，这里用同一张字表。

local xinggong = fk.CreateSkill {
  name = "tj227__xinggong",
}

Fk:loadTranslationTable{
  ["tj227__xinggong"] = "兴功",
  [":tj227__xinggong"] = "出牌阶段限一次，你可以减一点体力上限获得本回合进入弃牌堆的牌名带有食物的牌，然后直到你的下个回合开始，你可以将一张牌名带有食物的牌当一张牌名带有食物的非装备牌使用。",

  ["#tj227__xinggong"] = "兴功：减1点体力上限，获得本回合进入弃牌堆的食物牌；直到你下回合开始，可以将食物牌当其他食物牌使用",
  ["@@tj227__xinggong"] = "兴功",
}

local FOOD_CHARS = { "桃", "酒", "谷", "粮", "宴", "梅", "肉", "果", "饼", "饭", "米", "茶",
  "羊", "牛", "马", "兔", "猪", "鸡", "鸭", "鹅", "鱼" }
local function isFoodName(name)
  local zh = Fk:translate(name, "zh_CN")
  for _, ch in ipairs(FOOD_CHARS) do
    if zh:find(ch, 1, true) then return true end
  end
  return false
end

xinggong:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#tj227__xinggong",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(xinggong.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    room:changeMaxHp(player, -1)
    if player.dead then return end
    local cards = {}
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
      for _, move in ipairs(e.data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(room.discard_pile, info.cardId) and isFoodName(Fk:getCardById(info.cardId).trueName) then
              table.insertIfNeed(cards, info.cardId)
            end
          end
        end
      end
    end, Player.HistoryTurn)
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, xinggong.name, nil, true, player)
      if player.dead then return end
    end
    room:setPlayerMark(player, "@@tj227__xinggong", 1)
    if not player:hasSkill("tj227__xinggong_viewas&", true) then
      room:handleAddLoseSkills(player, "tj227__xinggong_viewas&", nil, false, true)
    end
  end,
})

xinggong:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj227__xinggong") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj227__xinggong", 0)
    room:handleAddLoseSkills(player, "-tj227__xinggong_viewas&", nil, false, true)
  end,
})

-- AI：要减 1 点体力上限，所以只在能拿回的食物牌够多时用（桃算 3，其余算 1，合计 ≥3），且体力上限 ≥3。
--     优先度放低，让它在出牌阶段靠后考虑（弃牌堆里的食物会更多）。
xinggong:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 0.5,
  think = function(self, ai)
    local player, room = ai.player, ai.room
    if player.maxHp < 3 then return nil end
    local seen, worth = {}, 0
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
      for _, move in ipairs(e.data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            local id = info.cardId
            if not seen[id] and table.contains(room.discard_pile, id) and isFoodName(Fk:getCardById(id).trueName) then
              seen[id] = true
              worth = worth + (Fk:getCardById(id).trueName == "peach" and 3 or 1)
            end
          end
        end
      end
    end, Player.HistoryTurn)
    if worth < 3 then return nil end
    return { {}, {} }, worth * 40
  end,
})

return xinggong
