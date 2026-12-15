
local fuji = fk.CreateSkill{
  name = "wzzz__fuji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__fuji"] = "伏骑",
  [":wzzz__fuji"] = "锁定技，当你使用【杀】或普通锦囊牌时，计算与你距离为2以内的其他角色均不能响应此牌。",

  ["$wzzz__fuji1"] = "既来之，休走之！",
  ["$wzzz__fuji2"] = "白马？哼！定叫他有来无回！",
}

fuji:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuji.name) and
      (data.card.trueName == "slash" or data.card:isCommonTrick()) and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return p:compareDistance(player, 2, "<=")
      end)
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(player.room:getOtherPlayers(player, false)) do
      if p:compareDistance(player, 2, "<=") then
        data:setDisresponsive(p)
      end
    end
  end,
})

return fuji
