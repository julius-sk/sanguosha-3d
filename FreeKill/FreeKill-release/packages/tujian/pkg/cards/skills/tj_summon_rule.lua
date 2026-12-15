-- 召唤单位的全局规则（见 pkg/summon_util.lua）：
-- 无回合；立刻弃置获得的牌（带 KEEP 标记的改为交给召唤者）；召唤者死亡时一同死亡。
local S = require "packages.tujian.pkg.summon_util"

local skill = fk.CreateSkill {
  name = "tj_summon_rule",
}

Fk:loadTranslationTable{
  ["tj_summon_rule"] = "召唤单位",
}

skill:addEffect(fk.PreTurnStart, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and S.isUnit(player)
  end,
  on_refresh = function(self, event, target, player, data)
    data.turn_end = true
  end,
})

skill:addEffect(fk.AfterCardsMove, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    if player.dead or not S.isUnit(player) or player:isKongcheng() then return false end
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then return true end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local ids = player:getCardIds("h")
    local owner = S.ownerOf(player)
    if player:getMark(S.KEEP) ~= 0 and owner and not owner.dead then
      room:moveCardTo(ids, Card.PlayerHand, owner, fk.ReasonPrey, skill.name, nil, false, owner)
    else
      room:throwCard(ids, skill.name, player, player)
    end
  end,
})

-- 召唤单位死亡后从场上拿掉（死亡流程已清空标记，这里在最后补上隐藏标记）
skill:addEffect(fk.Deathed, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player.dead and player.tj_is_unit and player:getMark(S.PHOTO_HIDDEN) == 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, S.PHOTO_HIDDEN, 1)
  end,
})

skill:addEffect(fk.Deathed, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return not player.dead and player:getMark(S.OWNER) == target.id and player:getMark(S.BOUND) ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:killPlayer({ who = player })
  end,
})

return skill
