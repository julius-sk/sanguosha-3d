
local zhuiji = fk.CreateSkill{
  name = "wzzz__zhuiji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__zhuiji"] = "追击",
  [":wzzz__zhuiji"] = "锁定技，你计算与体力值不大于你的其他角色的距离为1；体力值大于你的角色不能响应你使用的【杀】。"..
  "当你使用【杀】指定距离为1的其他角色为目标后，其选择一项：1.弃置一张牌；2.重铸装备区里的所有牌。",

  ["#wzzz__zhuiji-discard"] = "追击：弃置一张牌，或点“取消”重铸装备区所有牌",
}

zhuiji:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhuiji.name) and
      data.card.trueName == "slash" and
      not data.to.dead and not data.to:isNude()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:doIndicate(player, { data.to })
    local equips = data.to:getCardIds("e")
    local cards = room:askToDiscard(data.to, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = zhuiji.name,
      prompt = "#wzzz__zhuiji-discard",
      cancelable = #equips > 0,
    })
    if #cards == 0 and #equips > 0 then
      room:recastCard(equips, data.to)
    end
  end,
})

zhuiji:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhuiji.name) and
      data.card.trueName == "slash" and
      table.find(data.tos, function (p)
        return p.hp > player.hp
      end)
  end,
  on_use = function (self, event, target, player, data)
    for _, p in ipairs(player.room.players) do
      if p.hp > player.hp then
        data:setDisresponsive(p)
      end
    end
  end,
})

zhuiji:addEffect("distance", {
  fixed_func = function(self, from, to)
    if from:hasSkill(zhuiji.name) and from.hp >= to.hp then
      return 1
    end
  end,
})

return zhuiji
