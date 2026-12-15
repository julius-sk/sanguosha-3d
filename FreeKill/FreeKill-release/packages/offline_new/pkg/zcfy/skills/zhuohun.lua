
local zhuohun = fk.CreateSkill{
  name = "sxfy__zhuohun",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["sxfy__zhuohun"] = "灼魂",
  [":sxfy__zhuohun"] = "锁定技，你的回合内：你的【闪】均视为【杀】；一名角色的勾玉首次变化颜色后，你摸一张牌。",
}

zhuohun:addEffect("filter", {
  audio_index = 3,
  anim_type = "offensive",
  card_filter = function(self, to_select, player)
    return player:hasSkill(zhuohun.name) and Fk:currentRoom():getCurrent() == player and
      to_select.trueName == "jink" and table.contains(player:getCardIds("h"), to_select.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("slash", card.suit, card.number)
  end,
})

---@return "green" | "yellow" | "red"
local function getHpColor(p)
  local r = p.hp * 3
  return r > 2 * p.maxHp and "green" or r > p.maxHp and "yellow" or "red"
end

---@type TrigSkelSpec<HpChangedTrigFunc>
local spec = {
  on_cost = function(self, event, target, player, data)
    local color = getHpColor(target)
    local dat = {
      tos = { target },
      extra_data = color,
    }
    if color == "green" then
      dat.anim_type = "control"
      dat.audio_index = 4
    elseif color == "yellow" then
      dat.anim_type = "control"
      dat.audio_index = 5
    else
      dat.anim_type = "offensive"
      dat.audio_index = 6
    end
    event:setCostData(self, dat)
    return true
  end,
  on_use = function(self, event, target, player, data)
    local skillName = zhuohun.name
    local room = player.room
    local color = event:getCostData(self).extra_data
    local mark = player:getTableMark("sxfy__zhuohun-turn")
    mark[tostring(target.id)] = mark[tostring(target.id)] or {}
    table.insert(mark[tostring(target.id)], color)
    room:setPlayerMark(player, "sxfy__zhuohun-turn", mark)
    player:drawCards(1, skillName)
  end,
}

zhuohun:addEffect(fk.HpChanged, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zhuohun.name) and player.room:getCurrent() == player and data.num < 0 then
      local color = getHpColor(target)
      --按原体力值计算颜色
      local r = (target.hp - data.num) * 3
      if color ~= (r > 2 * target.maxHp and "green" or r > target.maxHp and "yellow" or "red") then
        return player:getTableMark("sxfy__zhuohun-turn")[tostring(target.id)] == nil
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

zhuohun:addEffect(fk.HpRecover, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zhuohun.name) and player.room:getCurrent() == player then
      local color = getHpColor(target)
      --按原体力值计算颜色
      local r = (target.hp - data.num) * 3
      if color ~= (r > 2 * target.maxHp and "green" or r > target.maxHp and "yellow" or "red") then
        return player:getTableMark("sxfy__zhuohun-turn")[tostring(target.id)] == nil
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

zhuohun:addEffect(fk.MaxHpChanged, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zhuohun.name) and player.room:getCurrent() == player then
      local color = getHpColor(target)
      --按原体力值计算颜色
      --FIXME: 体力上限的变化可能伴随体力值溢出调整，这里获取不到体力值的变化量，导致计算可能会有偏差
      local r = target.hp * 3
      local m = target.maxHp - data.num
      if color ~= (r > 2 * m and "green" or r > m and "yellow" or "red") then
        return player:getTableMark("sxfy__zhuohun-turn")[tostring(target.id)] == nil
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

return zhuohun
