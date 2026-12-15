-- General: 乐诸葛果 (tj155__lezhugeguo) / Skill: 羲笛 (tj155__xidi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/xidi.lua (FreeKill community package, GPL-3.0)
local R = require "packages.tujian.pkg.part07.rhyme_util"

local tj155__xidi = fk.CreateSkill {
  name = "tj155__xidi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj155__xidi"] = "羲笛",
  [":tj155__xidi"] = "锁定技，游戏开始时，你的起始手牌增加“笛”标记。“笛”不计入你的手牌上限。准备阶段和结束阶段，你观看牌堆顶的X张牌，然后将这些牌以任意顺序置于牌堆顶或牌堆底。你于回合外失去“笛”牌时，你观看牌堆顶的X张牌然后选择一张牌获得并标记为“笛”。当你连续使用两张押韵的“笛”牌时，你摸X张牌。（X为你的“笛”数，至少为1且至多为7）",

  ["@@tj155__xidi-inhand"] = "笛",
  ["#tj155__xidi-get"] = "羲笛：选择一张牌获得并标记为“笛”",
  ["#tj155__xidi-rhyme"] = "羲笛：押韵",

}

tj155__xidi:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj155__xidi.name) and not player:isKongcheng()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, id in ipairs(player:getCardIds("h")) do
      room:setCardMark(Fk:getCardById(id), "@@tj155__xidi-inhand", 1)
    end
  end,
})

tj155__xidi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj155__xidi.name) and (player.phase == Player.Start or player.phase == Player.Finish)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = #table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):getMark("@@tj155__xidi-inhand") > 0
    end)
    n = math.min(n, 7)
    n = math.max(n, 1)
    room:askToGuanxing(player, {
      cards = room:getNCards(n),
      skill_name = tj155__xidi.name,
    })
  end,
})

local function diNum(player)
  local n = #table.filter(player:getCardIds("h"), function (id)
    return Fk:getCardById(id):getMark("@@tj155__xidi-inhand") > 0
  end)
  return math.max(1, math.min(n, 7))
end

-- 回合外失去“笛”牌时：观看牌堆顶 X 张，选一张获得并标记为“笛”（其余原样留在牌堆顶）
-- “笛”标记带 -inhand 后缀，离开手牌时引擎会清掉，所以在移动前记下来
tj155__xidi:addEffect(fk.BeforeCardsMove, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(tj155__xidi.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand and Fk:getCardById(info.cardId):getMark("@@tj155__xidi-inhand") > 0 then
            move.extra_data = move.extra_data or {}
            move.extra_data.tj155__xidi_lost = (move.extra_data.tj155__xidi_lost or 0) + 1
          end
        end
      end
    end
  end,
})

tj155__xidi:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(tj155__xidi.name) or player.room.current == player then return end
    for _, move in ipairs(data) do
      if move.from == player and move.extra_data and move.extra_data.tj155__xidi_lost then
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = room:getNCards(diNum(player))
    if #ids == 0 then return end
    local id = room:askToChooseCard(player, {
      target = player,
      flag = { card_data = { { "Top", ids } } },
      skill_name = tj155__xidi.name,
      prompt = "#tj155__xidi-get",
    })
    room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonJustMove, tj155__xidi.name, nil, false, player, "@@tj155__xidi-inhand")
  end,
})

-- 连续使用两张押韵的“笛”牌时摸 X 张：使用前记下此牌是不是“笛”
tj155__xidi:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj155__xidi.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    local ids = Card:getIdList(data.card)
    local is_di = #ids > 0 and table.every(ids, function (id)
      return Fk:getCardById(id):getMark("@@tj155__xidi-inhand") > 0
    end)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj155__xidi_di = is_di
    -- 上一张牌的记录挪到 prev，再写入本张
    local last = player:getMark("tj155__xidi_last")
    data.extra_data.tj155__xidi_prev = last ~= 0 and last or nil
    player.room:setPlayerMark(player, "tj155__xidi_last", is_di and (R.rhyme(data.card) or "?") or "-")
  end,
})

tj155__xidi:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj155__xidi.name) and data.extra_data and data.extra_data.tj155__xidi_di then
      local prev = data.extra_data.tj155__xidi_prev
      local now = R.rhyme(data.card)
      return prev ~= nil and now ~= nil and prev == now
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(diNum(player), tj155__xidi.name)
  end,
})

tj155__xidi:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return card:getMark("@@tj155__xidi-inhand") > 0
  end,
})

tj155__xidi:addLoseEffect(function (self, player, is_death)
  local room = player.room
  for _, id in ipairs(player:getCardIds("h")) do
    room:setCardMark(Fk:getCardById(id), "@@tj155__xidi-inhand", 0)
  end
end)

return tj155__xidi
