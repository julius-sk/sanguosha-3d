
local gaishi = fk.CreateSkill {
  name = "gaishi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["gaishi"] = "盖世",
  [":gaishi"] = "锁定技，座次数小于你的角色不能响应你使用的牌，座次数大于你的角色受到你造成的伤害+1。当你体力为1时，此技能不受座次限制。",
}

gaishi:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(gaishi.name) and
      (player.hp == 1 or data.to.seat > player.seat)
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(1)
  end,
})

gaishi:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(gaishi.name) then
      if data.card.trueName == "slash" then
        return player.hp == 1 or table.find(data.tos, function(p)
          return p.seat < player.seat
        end)
      elseif data.card:isCommonTrick() then
        return player.hp == 1 or table.find(player.room.alive_players, function(p)
          return p.seat < player.seat
        end)
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    if player.hp == 1 then
      data:setDisresponsive()
    else
      for _, p in ipairs(player.room.alive_players) do
        if p.seat < player.seat then
          data:setDisresponsive(p)
        end
      end
    end
  end,
})

return gaishi
