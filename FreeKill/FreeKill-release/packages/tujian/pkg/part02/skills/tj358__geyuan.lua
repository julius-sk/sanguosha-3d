-- General: 刘徽 (tj358__liuhui) / Skill: 割圆 (tj358__geyuan)
-- original
local geyuan = fk.CreateSkill {
  name = "tj358__geyuan",
}

Fk:loadTranslationTable{
  ["tj358__geyuan"] = "割圆",
  [":tj358__geyuan"] = "当你使用或打出X点的牌时（X为圆周率中小数点后第一位的值），你可以摸Y张牌并令X改为后移一位的值（Y为你发动技能的次数，且至多为π）",

  ["@tj358__geyuan"] = "割圆",
  ["#tj358__geyuan-invoke"] = "割圆：你可以摸%arg张牌，并令X改为圆周率后移一位的值",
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

local function makeSpec(is_use)
  return {
    anim_type = "drawcard",
    can_trigger = function(self, event, target, player, data)
      if target == player and player:hasSkill(geyuan.name) then
        local x = getGeyuanX(player)
        local number = data.card.number
        -- tj358__jieshu: cards with number >= 10 count as "0" when used
        return number == x or (is_use and x == 0 and number >= 10 and player:hasSkill("tj358__jieshu"))
      end
    end,
    on_cost = function(self, event, target, player, data)
      local y = math.min(player:usedSkillTimes(geyuan.name, Player.HistoryGame) + 1, 3)
      return player.room:askToSkillInvoke(player, {
        skill_name = geyuan.name,
        prompt = "#tj358__geyuan-invoke:::"..y,
      })
    end,
    on_use = function(self, event, target, player, data)
      -- the use history already includes this invocation
      local y = math.min(math.max(player:usedSkillTimes(geyuan.name, Player.HistoryGame), 1), 3)
      player:drawCards(y, geyuan.name)
      if not player.dead then
        shiftGeyuanX(player)
      end
    end,
  }
end

geyuan:addEffect(fk.CardUsing, makeSpec(true))
geyuan:addEffect(fk.CardResponding, makeSpec(false))

geyuan:addAcquireEffect(function (self, player, is_start)
  player.room:setPlayerMark(player, "@tj358__geyuan", tostring(getGeyuanX(player)))
end)

geyuan:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tj358__geyuan", 0)
end)

-- AI: 纯收益（摸牌），总是发动
geyuan:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return geyuan
