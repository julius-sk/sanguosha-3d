-- General: 神赵云 (tj364__shenzhaoyun) / Skill: 斩将 (tj364__zhanjiang)
-- adapted from shzl/pkg/god/skills/zhanjiang.lua 和 ol/pkg/ol_derived/skills/blood_sword.lua (GPL-3.0)
--
-- 「你装备的【青釭剑】视为【赤血青锋】」的做法：两把剑都是黑桃 6、攻击范围 2，【青釭剑】本身已经无视防具，
-- 所以这里不做牌名转化（filter），而是在你装备着【青釭剑】时直接补上【赤血青锋】多出来的那一半效果：
-- 目标不能使用或打出手牌，直到此【杀】结算完毕（照搬 blood_sword 的写法，标记名换成本技能的）。
local zhanjiang = fk.CreateSkill {
  name = "tj364__zhanjiang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj364__zhanjiang"] = "斩将",
  [":tj364__zhanjiang"] = "锁定技，准备阶段，如果其他角色的场上有【青釭剑】，你获得之。当你装备的【青釭剑】视为【赤血青锋】。",
}

local SEAL = "tj364__zhanjiang_seal" -- 角色标记：被赤血青锋封住手牌的层数

---@param player Player
local function hasSword(player)
  return table.find(player:getCardIds("e"), function (id)
    return Fk:getCardById(id).name == "qinggang_sword"
  end) ~= nil
end

zhanjiang:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhanjiang.name) and player.phase == Player.Start and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return table.find(p:getCardIds("ej"), function (id)
          return Fk:getCardById(id).name == "qinggang_sword"
        end) ~= nil
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local moves = {}
    for _, p in ipairs(room:getOtherPlayers(player)) do
      local cards = table.filter(p:getCardIds("ej"), function (id)
        return Fk:getCardById(id).name == "qinggang_sword"
      end)
      if #cards > 0 then
        table.insert(moves, {
          ids = cards,
          from = p,
          to = player,
          toArea = Card.PlayerHand,
          moveReason = fk.ReasonPrey,
          moveVisible = true,
          skillName = zhanjiang.name,
          proposer = player,
        })
      end
    end
    if #moves > 0 then
      room:moveCards(table.unpack(moves))
    end
  end,
})

-- 赤血青锋：使用【杀】指定目标后，目标不能使用或打出手牌，直到此【杀】结算完毕
zhanjiang:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhanjiang.name) and hasSword(player) and
      data.card and data.card.trueName == "slash" and not data.to.dead
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.to:addQinggangTag(data)
    player.room:addPlayerMark(data.to, SEAL)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj364__zhanjiang = data.extra_data.tj364__zhanjiang or {}
    local key = tostring(data.to.id)
    data.extra_data.tj364__zhanjiang[key] = (data.extra_data.tj364__zhanjiang[key] or 0) + 1
  end,
})

zhanjiang:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.extra_data and data.extra_data.tj364__zhanjiang
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for key, num in pairs(data.extra_data.tj364__zhanjiang) do
      local p = room:getPlayerById(tonumber(key))
      if p:getMark(SEAL) > 0 then
        room:removePlayerMark(p, SEAL, num)
      end
    end
    data.extra_data.tj364__zhanjiang = nil
  end,
})

local function sealed(player, card)
  if player:getMark(SEAL) > 0 then
    local subcards = card:isVirtual() and card.subcards or { card.id }
    return #subcards > 0 and table.every(subcards, function(id)
      return table.contains(player:getCardIds("h"), id)
    end)
  end
end

zhanjiang:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return sealed(player, card)
  end,
  prohibit_response = function(self, player, card)
    return sealed(player, card)
  end,
})

return zhanjiang
