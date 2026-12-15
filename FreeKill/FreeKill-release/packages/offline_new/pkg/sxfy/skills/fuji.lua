local fuji = fk.CreateSkill {
  name = "sxfy__fuji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["sxfy__fuji"] = "伏骑",
  [":sxfy__fuji"] = "锁定技，你和与你距离为1的角色互相使用的【杀】不能被对方响应。",
}

fuji:addEffect(fk.CardUsing, {
  can_trigger = function(self, event, target, player, data)
    if not (data.card.trueName == "slash" and player:hasSkill(fuji.name)) then
      return false
    end

    if target == player then
      return table.find(data.tos, function(p) return p:distanceTo(player) == 1 end)
    else
      return table.find(data.tos, function(p) return p == player and target:distanceTo(player) == 1 end)
    end
  end,
  on_use = function(self, event, target, player, data)
    if target == player then
      for _, p in ipairs(player.room.players) do
        if p:distanceTo(player) == 1 then
          data:setDisresponsive(p)
        end
      end
    else
      data:setDisresponsive(player)
    end
  end,
})

return fuji
