
local moji = fk.CreateSkill {
  name = "ofl__moji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__moji"] = "魔戟",
  [":ofl__moji"] = "锁定技，若你没有装备武器，你的【杀】额外指定计算与目标距离为1的角色。",
}

moji:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(moji.name) and
      data.card.trueName == "slash" and
      #player:getEquipments(Card.SubtypeWeapon) == 0 and
      table.find(data:getExtraTargets({ bypass_distances = true }), function (p)
        return table.find(data.tos, function (p2)
          return p:distanceTo(p2) == 1
        end) ~= nil
      end)
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(data:getExtraTargets({ bypass_distances = true })) do
      if table.find(data.tos, function (p2)
        return p:distanceTo(p2) == 1
      end) then
        player.room:doIndicate(player, {p})
        data:addTarget(p)
      end
    end
  end,
})

return moji
