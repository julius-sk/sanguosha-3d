-- 大小王：西汉秘宝（小王，xihan_treasure）与古筝雷鬼（大王，guzheng_thunder）。
-- 用户 2026-12-11 的规则：
--   小王可当任意基本牌使用或打出；大王可当任意基本牌或锦囊牌使用。
--   （原文是「非延时类锦囊牌」；2026-12-14 用户实战反馈改为延时锦囊也可以。牌名只取牌堆里有的，见 tj_joker_viewas.lua）
--   在牌堆 / 弃牌堆里无花色；进入角色区域时随机获得一种花色（小王：黑桃或梅花；大王：红桃或方块）。
--   作为判定牌翻出时须重新判定；拼点时大于所有普通点数牌，大王大于小王。
local skill = fk.CreateSkill {
  name = "tj_joker_skill",
}

local JOKERS = { xihan_treasure = true, guzheng_thunder = true }
local VIEWAS = "tj_joker_viewas&"
local SUIT_MARK = "tj_joker_suit-inarea"

skill:addEffect("cardskill", {
  can_use = Util.FalseFunc,
})

-- 花色：在角色区域内时按标记显示花色
skill:addEffect("filter", {
  global = true,
  mute = true,
  card_filter = function(self, card, player)
    return card and JOKERS[card.name] and card:getMark(SUIT_MARK) ~= 0
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard(card.name, card:getMark(SUIT_MARK), card.number)
  end,
})

-- 进入角色区域时定花色；按手里有没有大小王增减转化技能
skill:addEffect(fk.AfterCardsMove, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    if player ~= player.room.players[1] then return false end -- 每次移动只处理一遍
    for _, move in ipairs(data) do
      for _, info in ipairs(move.moveInfo) do
        if JOKERS[Fk:getCardById(info.cardId, true).name] then return true end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      local to = move.to
      if to and (move.toArea == Card.PlayerHand or move.toArea == Card.PlayerEquip or move.toArea == Card.PlayerJudge) then
        for _, info in ipairs(move.moveInfo) do
          local card = Fk:getCardById(info.cardId, true)
          if JOKERS[card.name] and room:getCardOwner(info.cardId) == to and card:getMark(SUIT_MARK) == 0 then
            local suits = card.name == "xihan_treasure" and { Card.Spade, Card.Club } or { Card.Heart, Card.Diamond }
            room:setCardMark(card, SUIT_MARK, table.random(suits))
            room:filterCard(info.cardId, to)
          end
        end
      end
    end
    for _, p in ipairs(room.players) do
      local has = table.find(p:getCardIds("h"), function(id)
        return JOKERS[Fk:getCardById(id, true).name]
      end) ~= nil
      if has and not p:hasSkill(VIEWAS, true) then
        room:handleAddLoseSkills(p, VIEWAS, nil, false, true)
      elseif not has and p:hasSkill(VIEWAS, true) then
        room:handleAddLoseSkills(p, "-" .. VIEWAS, nil, false, true)
      end
    end
  end,
})

-- 判定：翻出大小王时重新判定
skill:addEffect(fk.AskForRetrial, {
  global = true,
  priority = 10,
  can_refresh = function(self, event, target, player, data)
    return target == player and data.card and JOKERS[Fk:getCardById(data.card:getEffectiveId(), true).name]
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    while data.card and JOKERS[Fk:getCardById(data.card:getEffectiveId(), true).name] and n < 5 do
      n = n + 1
      local id = room:getNCards(1)[1]
      room:changeJudge{
        card = Fk:getCardById(id),
        player = player,
        data = data,
        skillName = skill.name,
      }
    end
  end,
})

-- 拼点：小王 14 点，大王 15 点
skill:addEffect(fk.PindianCardsDisplayed, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return player == data.from
  end,
  on_refresh = function(self, event, target, player, data)
    local function fix(card)
      if not card then return end
      local name = Fk:getCardById(card:getEffectiveId(), true).name
      if name == "xihan_treasure" then card.number = 14
      elseif name == "guzheng_thunder" then card.number = 15 end
    end
    fix(data.fromCard)
    for _, to in ipairs(data.tos) do
      if data.results[to] then fix(data.results[to].toCard) end
    end
  end,
})

-- AI：王是万能牌，弃牌时最后弃（比【桃】的 7 还高）
skill:addAI(Fk.Ltk.AI.newCardSkillStrategy {
  keep_value = 8,
  use_value = 0,
  use_priority = 0,
})

return skill
