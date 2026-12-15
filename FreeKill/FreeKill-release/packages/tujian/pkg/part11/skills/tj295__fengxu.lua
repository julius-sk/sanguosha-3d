-- Unit: 白马义从 / Skill: 封胥 (tj295__fengxu)  -- original
-- 「玩家角色」＝不是召唤单位的角色；「全场最少」含并列。
local S = require "packages.tujian.pkg.summon_util"

local fengxu = fk.CreateSkill {
  name = "tj295__fengxu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj295__fengxu"] = "封胥",
  [":tj295__fengxu"] = "阵法技，锁定技，每回合每项各限一次，与你处于同一队列的玩家角色体力值或装备数或手牌数变化为全场最少后，你令其摸一张。当你死亡时，公孙瓒获得此技能。",
}

local getters = {
  hp = function(p) return p.hp end,
  equip = function(p) return #p:getCardIds("e") end,
  hand = function(p) return p:getHandcardNum() end,
}

local function isLeast(room, p, kind)
  local f = getters[kind]
  return table.every(room.alive_players, function(q) return f(q) >= f(p) end)
end

local function ok(player, p, kind)
  return not p.dead and not S.isUnit(p) and player:getMark("tj295__fengxu_" .. kind .. "-turn") == 0 and
    (S.inFormation(player, p) or (p == player and S.inFormation(player, player))) and isLeast(player.room, p, kind)
end

local function run(player, list)
  local room = player.room
  for _, v in ipairs(list) do
    local p, kind = v[1], v[2]
    if ok(player, p, kind) then
      room:setPlayerMark(player, "tj295__fengxu_" .. kind .. "-turn", 1)
      p:drawCards(1, fengxu.name)
    end
  end
end

fengxu:addEffect(fk.HpChanged, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fengxu.name) and ok(player, target, "hp")
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    run(player, { { target, "hp" } })
  end,
})

fengxu:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(fengxu.name) then return false end
    local list = {}
    for _, move in ipairs(data) do
      for _, p in ipairs{ move.from, move.to } do
        for _, info in ipairs(move.moveInfo) do
          local kind
          if (p == move.from and info.fromArea == Card.PlayerHand) or (p == move.to and move.toArea == Card.PlayerHand) then
            kind = "hand"
          elseif (p == move.from and info.fromArea == Card.PlayerEquip) or (p == move.to and move.toArea == Card.PlayerEquip) then
            kind = "equip"
          end
          if kind and ok(player, p, kind) and
            not table.find(list, function(v) return v[1] == p and v[2] == kind end) then
            table.insert(list, { p, kind })
          end
        end
      end
    end
    if #list > 0 then
      event:setCostData(self, { list = list })
      return true
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    run(player, event:getCostData(self).list)
  end,
})

return fengxu
