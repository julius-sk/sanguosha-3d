-- General: 刘徽 (tj358__liuhui) / Skill: 解术 (tj358__jieshu)
-- original
local jieshu = fk.CreateSkill {
  name = "tj358__jieshu",
}

Fk:loadTranslationTable{
  ["tj358__jieshu"] = "解术",
  [":tj358__jieshu"] = "你点数不小于10的牌不计入手牌上限，并在使用时视为满足“割圆”中的点数0。其他角色对你使用点数小于等于X的牌时，你可以发动一次“重差”然后令其无效。",

  ["#tj358__jieshu-invoke"] = "解术：你可以重铸一张牌并令“割圆”的X后移一位（发动“重差”），令%arg无效",
}

-- Decimal digits of pi (first 100, then wrapping around).
local PI_DIGITS = "1415926535897932384626433832795028841971693993751058209749445923078164062862089986280348253421170679"

-- Player mark "tj358__geyuan_idx": how many times X has been shifted (0-based index into the digits).
-- Player mark "@tj358__geyuan": the current X, shown as a string.
---@param player Player
---@return integer
local function getGeyuanX(player)
  local idx = player:getMark("tj358__geyuan_idx") % #PI_DIGITS
  return tonumber(PI_DIGITS:sub(idx + 1, idx + 1))
end

---@param player ServerPlayer
local function shiftGeyuanX(player)
  local room = player.room
  room:addPlayerMark(player, "tj358__geyuan_idx", 1)
  room:setPlayerMark(player, "@tj358__geyuan", tostring(getGeyuanX(player)))
end

-- NOTE: the "counts as number 0 for 割圆" part lives in tj358__geyuan.lua.

jieshu:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jieshu.name) and data.from ~= player and
      player:hasSkill("tj358__geyuan") and not player:isNude() and
      data.card.number > 0 and data.card.number <= getGeyuanX(player)
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = jieshu.name,
      prompt = "#tj358__jieshu-invoke:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    -- perform 重差: recast a card and shift X
    room:recastCard(event:getCostData(self).cards, player, "tj358__zhongcha")
    if not player.dead then
      shiftGeyuanX(player)
    end
    -- the card is nullified
    data.use.nullifiedTargets = table.simpleClone(room.players)
  end,
})

jieshu:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return player:hasSkill(jieshu.name) and card.number >= 10
  end,
})

-- AI: 对自己有害的牌（伤害牌，或非队友使用的非增益牌）才重铸最不值钱的一张牌令其无效
local jieshu_good = { "peach", "analeptic", "ex_nihilo", "amazing_grace", "god_salvation" }
jieshu:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local use = e and e.data
    if not (use and use.card) then return {}, 0 end
    local harmful = use.card.is_damage_card or
      (not ai:isFriend(use.from) and not table.contains(jieshu_good, use.card.trueName))
    if not harmful then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if #cards == 0 then return {}, 0 end
    return { cards[1] }, 1
  end,
})

return jieshu
