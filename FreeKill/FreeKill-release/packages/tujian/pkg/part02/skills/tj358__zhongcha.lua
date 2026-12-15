-- General: 刘徽 (tj358__liuhui) / Skill: 重差 (tj358__zhongcha)
-- original
local zhongcha = fk.CreateSkill {
  name = "tj358__zhongcha",
}

Fk:loadTranslationTable{
  ["tj358__zhongcha"] = "重差",
  [":tj358__zhongcha"] = "出牌阶段限π次，若你拥有技能\"割圆\"，你可以重铸一张牌并令“割圆”中的X改为后移一位的值。",

  ["#tj358__zhongcha"] = "重差：重铸一张牌，令“割圆”中的X改为后移一位的值（每阶段限三次）",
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

zhongcha:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#tj358__zhongcha",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    -- "π times" is read as 3 times
    return player:usedSkillTimes(zhongcha.name, Player.HistoryPhase) < 3 and player:hasSkill("tj358__geyuan")
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:recastCard(effect.cards, player, zhongcha.name)
    if not player.dead then
      shiftGeyuanX(player)
    end
  end,
})

-- AI: 重铸后 X 后移一位；只有新的 X 能对上手里另一张牌的点数（X=0 时对上 10 以上，需解术）才用，重铸最不值钱的牌
zhongcha:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local idx = (player:getMark("tj358__geyuan_idx") + 1) % #PI_DIGITS
    local x = tonumber(PI_DIGITS:sub(idx + 1, idx + 1))
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local function match(id)
      local n = Fk:getCardById(id).number
      return n == x or (x == 0 and n >= 10 and player:hasSkill("tj358__jieshu"))
    end
    for _, id in ipairs(cards) do
      if table.find(player:getCardIds("h"), function(h) return h ~= id and match(h) end) then
        return { { id }, {} }, 20
      end
    end
  end,
})

return zhongcha
