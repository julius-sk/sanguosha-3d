-- General: 韩龙 (tj077__hanlong) / Skill: 潜行
-- 原创实现。判断：
--   * ②的四种状态按伤害属性给：冰 / 火 / 雷 / 毒伤害各一种（毒是第四种属性，用户 2026-12-12 裁定）；
--     多个韩龙在场也只结算一次；状态持续到受伤角色的下一个回合结束（本回合受伤则本回合结束）；
--   * 「获得过以上所有效果」：四种都获得过（不必同时）后，只触发一次：永久不能成为【桃】的目标并失去1点体力；
--   * ③免疫所有属性伤害（火 / 雷 / 冰 / 毒）；
--   * ③的转化只用手牌和装备区的牌，“刺”由刺北使用；没有【冰杀】牌时♣不能转化。
local qianxing = fk.CreateSkill {
  name = "tj077__qianxing",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj077__qianxing"] = "潜行",
  [":tj077__qianxing"] = "锁定技，①游戏开始时，将牌堆中随机四张不同花色的牌置于你的武将牌上，称为“刺”。②若你在场上，有角色受到属性伤害后获得以下效果。冰杀-冻伤：令其随机弃置一半手牌（向上取整）。火杀-灼伤：令其下一次受到的伤害+1直到其回合结束。雷杀-麻痹：令其使用的下一张牌无效直到其回合结束。毒杀-中毒：令其不能使用或打出♥️牌直到其回合结束。当一名角色获得过以上所有效果后，其无法成为【桃】的目标并失去一点体力。③若你的武将牌上有“刺”，你免疫属性伤害；你可以将♠️牌当雷【杀】，♥️牌当火【杀】，♣️牌当冰【杀】，♦️牌当毒【杀】。",

  ["tj077__ci"] = "刺",
  ["@@tj077__frost"] = "冻伤",
  ["@@tj077__burn"] = "灼伤",
  ["@@tj077__numb"] = "麻痹",
  ["@@tj077__poison"] = "中毒",
  ["@@tj077__doom"] = "绝症",
  ["#tj077__qianxing"] = "潜行：将♠当雷【杀】、♥当火【杀】、♣当冰【杀】、♦当毒【杀】使用或打出",
  ["#tj077__qianxing_doom"] = "%from 获得过全部四种状态，无法成为【桃】的目标",
}

local PILE = "tj077__ci"
local KINDS = { "frost", "burn", "numb", "poison" }

local function slashNameOf(suit)
  local name = ({ [Card.Spade] = "thunder__slash", [Card.Heart] = "fire__slash",
    [Card.Club] = "ice__slash", [Card.Diamond] = "tj_poison__slash" })[suit]
  if name and Fk.all_card_types[name] then return name end
end

local function firstHanlong(room)
  return table.find(room:getAlivePlayers(), function(p) return p:hasSkill(qianxing.name) end)
end

-- ① 游戏开始：四张不同花色的“刺”
qianxing:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qianxing.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = {}
    for _, suit in ipairs{ Card.Spade, Card.Heart, Card.Club, Card.Diamond } do
      local cands = table.filter(room.draw_pile, function(id) return Fk:getCardById(id).suit == suit end)
      if #cands > 0 then table.insert(ids, table.random(cands)) end
    end
    if #ids > 0 then player:addToPile(PILE, ids, true, qianxing.name) end
  end,
})

-- ② 属性伤害后的状态
qianxing:addEffect(fk.Damaged, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target.dead or firstHanlong(player.room) ~= player then return false end
    return data.damageType == fk.IceDamage or data.damageType == fk.FireDamage or
      data.damageType == fk.ThunderDamage or data.damageType == fk.TjPoisonDamage
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local kind
    if data.damageType == fk.IceDamage then kind = "frost"
    elseif data.damageType == fk.FireDamage then kind = "burn"
    elseif data.damageType == fk.ThunderDamage then kind = "numb"
    else kind = "poison" end
    room:addTableMarkIfNeed(target, "tj077__got", kind)
    if kind == "frost" then
      local hand = table.filter(target:getCardIds("h"), function(id) return not target:prohibitDiscard(id) end)
      local n = math.ceil(target:getHandcardNum() / 2)
      if n > 0 and #hand > 0 then
        room:throwCard(table.random(hand, math.min(n, #hand)), qianxing.name, target, target)
      end
    else
      room:setPlayerMark(target, "@@tj077__" .. kind, 1)
    end
    if target.dead or target:getMark("@@tj077__doom") > 0 then return end
    local got = target:getTableMark("tj077__got")
    if table.every(KINDS, function(k) return table.contains(got, k) end) then
      room:setPlayerMark(target, "@@tj077__doom", 1)
      room:sendLog{ type = "#tj077__qianxing_doom", from = target.id }
      room:loseHp(target, 1, qianxing.name)
    end
  end,
})

-- 灼伤：下一次受到的伤害+1
qianxing:addEffect(fk.DamageInflicted, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj077__burn") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj077__burn", 0)
    data:changeDamage(1)
  end,
})

-- 麻痹：使用的下一张牌无效
qianxing:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj077__numb") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj077__numb", 0)
    data.toCard = nil
    data.nullifiedTargets = table.simpleClone(room.players)
  end,
})

-- 状态在其回合结束时消失
qianxing:addEffect(fk.TurnEnd, {
  can_refresh = function(self, event, target, player, data)
    return target == player and (player:getMark("@@tj077__burn") > 0 or player:getMark("@@tj077__numb") > 0 or
      player:getMark("@@tj077__poison") > 0)
  end,
  on_refresh = function(self, event, target, player, data)
    for _, k in ipairs{ "burn", "numb", "poison" } do
      player.room:setPlayerMark(player, "@@tj077__" .. k, 0)
    end
  end,
})

qianxing:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and player:getMark("@@tj077__poison") > 0 and card.suit == Card.Heart
  end,
  prohibit_response = function(self, player, card)
    return card and player:getMark("@@tj077__poison") > 0 and card.suit == Card.Heart
  end,
  is_prohibited = function(self, from, to, card)
    return card and card.trueName == "peach" and to and to:getMark("@@tj077__doom") > 0
  end,
})

-- ③ 免疫属性伤害
qianxing:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qianxing.name) and #player:getPile(PILE) > 0 and
      data.damageType ~= fk.NormalDamage
  end,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
  end,
})

-- ③ 转化
qianxing:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#tj077__qianxing",
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and slashNameOf(Fk:getCardById(to_select).suit) ~= nil
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local name = slashNameOf(Fk:getCardById(cards[1]).suit)
    if not name then return end
    local c = Fk:cloneCard(name)
    c.skillName = qianxing.name
    c:addSubcard(cards[1])
    return c
  end,
  enabled_at_play = function(self, player)
    return #player:getPile(PILE) > 0
  end,
  enabled_at_response = function(self, player, response)
    return #player:getPile(PILE) > 0
  end,
})

-- AI（转化属性杀）：出牌阶段试两张最不值钱的牌，挑收益最高的目标；响应时交给引擎默认
qianxing:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local best, best_val = nil, 0
    for i = 1, math.min(2, #cards) do
      ai:selectCard(cards[i], true)
      local card = ai:getSelectedCard()
      if card then
        for targets in self:searchTargetSelections(ai) do
          if #targets > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = ai.player, tos = targets, card = card }
            end) - ai:getCardValue(cards[i], "keep_value") / 10
            if v > best_val then best, best_val = { { cards[i] }, targets }, v end
          end
        end
      end
      ai:unSelectAllTargets()
      ai:selectCard(cards[i], false)
    end
    return best, best_val
  end,
})

return qianxing
