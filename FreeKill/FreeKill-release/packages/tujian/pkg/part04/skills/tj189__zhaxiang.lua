-- General: 界黄盖 (tj189__jiehuanggai)
-- Skill: 诈降 (tj189__zhaxiang)
-- adapted from standard_ex/pkg/general/skills/zhaxiang.lua

local zhaxiang = fk.CreateSkill{
  name = "tj189__zhaxiang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj189__zhaxiang"] = "诈降",
  [":tj189__zhaxiang"] = "锁定技，当你失去1点体力后，你摸3张牌；回合结束时，摸X张牌，你于每回合使用的前X张【杀】无距离限制、不计入次数且不能被响应（X为你已损失的体力值的一半，向上取整）。",
}

local count_mark = "tj189__zhaxiang_slash-turn"

---@param player Player
local function getX(player)
  return (player:getLostHp() + 1) // 2
end

zhaxiang:addEffect(fk.HpLost, {
  anim_type = "drawcard",
  trigger_times = function(self, event, target, player, data)
    return data.num
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(3, zhaxiang.name)
  end,
})

zhaxiang:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhaxiang.name) and getX(player) > 0
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(getX(player), zhaxiang.name)
  end,
})

zhaxiang:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.card.trueName == "slash" and player:hasSkill(zhaxiang.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if player:hasSkill(zhaxiang.name) and player:getMark(count_mark) < getX(player) then
      data.extraUse = true
      data.disresponsiveList = table.simpleClone(room.players)
    end
    room:addPlayerMark(player, count_mark, 1)
  end,
})

zhaxiang:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return card and card.trueName == "slash" and player:hasSkill(zhaxiang.name) and
      player:getMark(count_mark) < getX(player)
  end,
  bypass_distances = function(self, player, skill, card)
    return card and card.trueName == "slash" and player:hasSkill(zhaxiang.name) and
      player:getMark(count_mark) < getX(player)
  end,
})

return zhaxiang
