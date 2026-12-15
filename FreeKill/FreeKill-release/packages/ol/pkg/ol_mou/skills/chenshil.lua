local chenshil = fk.CreateSkill {
  name = "chenshil",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["chenshil"] = "沉势",
  [":chenshil"] = "锁定技，你对体力值与已损失体力值均小于你的角色使用的伤害牌结算完成后，若未造成伤害，"..
  "你对此牌所有目标造成1点伤害。",

  ["$chenshil1"] = "",
  ["$chenshil2"] = "",
}

chenshil:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return data.from == player and player:hasSkill(chenshil.name) and
      data.card.is_damage_card and not data.damageDealt and
      table.find(data.tos, function(p)
        return not p.dead and p.hp < player.hp and p:getLostHp() < player:getLostHp()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local tos = table.filter(player.room:getAlivePlayers(), function(p)
      return table.contains(data.tos, p)
    end)
    event:setCostData(self, { tos = tos })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      if not p.dead then
        room:damage{
          from = player,
          to = p,
          damage = 1,
          skillName = chenshil.name,
        }
      end
    end
  end,
})

return chenshil
