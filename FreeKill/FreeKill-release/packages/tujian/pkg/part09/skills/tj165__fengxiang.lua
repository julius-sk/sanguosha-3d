-- General: 刘永 (tj165__liuyong) / Skill: 封乡
-- adapted from tenyear/pkg/tenyear_huicui/skills/fengxiang.lua
local fengxiang = fk.CreateSkill {
  name = "tj165__fengxiang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj165__fengxiang"] = "封乡",
  [":tj165__fengxiang"] = "锁定技，当你受到伤害后，手牌中“隙”唯一最多的角色回复1点体力（若没有则改为你摸两张牌），一名角色的手牌数增加或减少后，若其不再为手牌中“隙”唯一最多的角色，你摸两张牌。",

  ["@@tj165__fengxiang"] = "隙最多",

}

local function getFengxiangPlayer(room)
  local nums = table.map(room.alive_players, function(p)
    return #table.filter(p:getCardIds("h"), function(id)
      return Fk:getCardById(id, true):getMark("@@tj165__zhuning-inhand") > 0
    end)
  end)
  local n = math.max(table.unpack(nums))
  if #table.filter(room.alive_players, function(p)
      return #table.filter(p:getCardIds("h"), function(id)
        return Fk:getCardById(id, true):getMark("@@tj165__zhuning-inhand") > 0
      end) == n
    end) > 1 then
      return 0
  else
    return room.alive_players[table.indexOf(nums, n)].id
  end
end

fengxiang:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fengxiang.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = getFengxiangPlayer(room)
    if to ~= 0 then
      to = room:getPlayerById(to)
      room:doIndicate(player, {to})
      if to:isWounded() then
        room:recover{
          who = to,
          num = 1,
          recoverBy = player,
          skillName = fengxiang.name
        }
      end
    else
      player:drawCards(2, fengxiang.name)
    end
  end,
})

fengxiang:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(fengxiang.name) then
      local to = getFengxiangPlayer(player.room)
      for _, move in ipairs(data) do
        -- only when the previous unique holder of the most "隙" no longer is
        if move.extra_data and move.extra_data.fengxiang and move.extra_data.fengxiang ~= 0 and
          move.extra_data.fengxiang ~= to then
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, fengxiang.name)
  end,
})

fengxiang:addEffect(fk.BeforeCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player:hasSkill(fengxiang.name, true) then
      for _, move in ipairs(data) do
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            return true
          end
        end
        if move.toArea == Card.PlayerHand then
          return true
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local id = getFengxiangPlayer(room)
    for _, p in ipairs(room.alive_players) do
      if p.id == id then
        room:setPlayerMark(p, "@@tj165__fengxiang", 1)
      else
        room:setPlayerMark(p, "@@tj165__fengxiang", 0)
      end
    end
    for _, move in ipairs(data) do
      move.extra_data = move.extra_data or {}
      move.extra_data.fengxiang = id
    end
  end,
})

fengxiang:addLoseEffect(function (self, player, is_death)
  local room = player.room
  for _, p in ipairs(room.alive_players) do
    room:setPlayerMark(p, "@@tj165__fengxiang", 0)
  end
end)

return fengxiang
