-- General: 界邓艾 (tj017__jiedengai) / Skill: 急袭 (tj017__jixi)
-- 图鉴原创；蓄谋（premeditate）用 utility 包现成的 Utility.premeditate 与 #premeditate_rule&
local U = require "packages.utility.utility"
local X = require "packages.tujian.pkg.part07.xumou_util"

local jixi = fk.CreateSkill{
  name = "tj017__jixi",
}

Fk:loadTranslationTable{
  ["tj017__jixi"] = "急袭",
  [":tj017__jixi"] = "你每次获得牌时，你可以进行一次蓄谋。每轮每项各限一次，你可以在回合外以下对应的时机使用一张蓄谋牌：①场上体力最大的角色发生变更后； ②有角色手牌数变化等于其当前体力值后；③场上的装备牌的数量发生变化后。",

  ["#tj017__jixi-xumou"] = "急袭：你可以将一张手牌蓄谋（扣置于判定区）",
  ["#tj017__jixi-use1"] = "急袭①（体力最大的角色变更）：你可以使用一张蓄谋牌",
  ["#tj017__jixi-use2"] = "急袭②（有角色手牌数变为其体力值）：你可以使用一张蓄谋牌",
  ["#tj017__jixi-use3"] = "急袭③（场上装备牌数量变化）：你可以使用一张蓄谋牌",
}

-- 获得牌时蓄谋
jixi:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(jixi.name) or player:isKongcheng() then return end
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand and #move.moveInfo > 0 then
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToCards(player, {
      min_num = 1, max_num = 1, include_equip = false,
      skill_name = jixi.name, prompt = "#tj017__jixi-xumou", cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    U.premeditate(player, event:getCostData(self).cards[1], jixi.name)
  end,
})

local function canUse(player, idx)
  return player:hasSkill(jixi.name) and player.room.current ~= player and
    player:getMark("tj017__jixi_" .. idx .. "-round") == 0 and #X.cards(player) > 0
end

local function useSpec(idx)
  return {
    on_cost = Util.TrueFunc,
    on_use = function(self, event, target, player, data)
      -- 取消使用不算用掉本轮的这一项
      if X.askToUse(player, jixi.name, "#tj017__jixi-use" .. idx) then
        player.room:setPlayerMark(player, "tj017__jixi_" .. idx .. "-round", 1)
      end
    end,
  }
end

local function topPlayers(room)
  local max, ids = -999, {}
  for _, p in ipairs(room.alive_players) do
    if p.hp > max then max, ids = p.hp, { p.id } elseif p.hp == max then table.insert(ids, p.id) end
  end
  table.sort(ids)
  return ids
end

-- ① 体力最大的角色发生变更后
local s1 = useSpec(1)
jixi:addEffect(fk.HpChanged, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return data.tj017__jixi_changed and data.tj017__jixi_changed[player.id] and canUse(player, 1)
  end,
  on_cost = s1.on_cost,
  on_use = s1.on_use,

  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(jixi.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local now = topPlayers(room)
    local old = player:getMark("tj017__jixi_top")
    room:setPlayerMark(player, "tj017__jixi_top", now)
    if type(old) == "table" and table.concat(old, ",") ~= table.concat(now, ",") then
      data.tj017__jixi_changed = data.tj017__jixi_changed or {}
      data.tj017__jixi_changed[player.id] = true
    end
  end,
})

-- ② 有角色手牌数变化后等于其当前体力值
local s2 = useSpec(2)
jixi:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if not canUse(player, 2) then return end
    local changed = {}
    for _, move in ipairs(data) do
      if move.to and move.toArea == Card.PlayerHand then table.insertIfNeed(changed, move.to) end
      if move.from then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then table.insertIfNeed(changed, move.from) break end
        end
      end
    end
    return table.find(changed, function(p) return not p.dead and p:getHandcardNum() == p.hp end) ~= nil
  end,
  on_cost = s2.on_cost,
  on_use = s2.on_use,
})

-- ③ 场上的装备牌数量发生变化后
local s3 = useSpec(3)
jixi:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if not canUse(player, 3) then return end
    local diff = 0
    for _, move in ipairs(data) do
      for _, info in ipairs(move.moveInfo) do
        if move.toArea == Card.PlayerEquip then diff = diff + 1 end
        if info.fromArea == Card.PlayerEquip then diff = diff - 1 end
      end
    end
    return diff ~= 0
  end,
  on_cost = s3.on_cost,
  on_use = s3.on_use,
})

jixi:addAcquireEffect(function(self, player)
  player.room:setPlayerMark(player, "tj017__jixi_top", topPlayers(player.room))
end)

-- AI (batch3): premeditate a 杀 or damage trick while holding >= 3 hand cards and fewer than 2 蓄谋 cards.
jixi:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.player:getHandcardNum() < 3 or #X.cards(ai.player) >= 2 then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      local c = Fk:getCardById(id)
      return c.trueName == "slash" or (c.type == Card.TypeTrick and c.is_damage_card)
    end)
    if #cards == 0 then return {}, 0 end
    return { cards[1] }, 1
  end,
})

return jixi
