
local youmi = fk.CreateSkill {
  name = "youmi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["youmi"] = "幽靡",
  [":youmi"] = "锁定技，你使用【杀】的伤害值和次数+X（X为场上“提线”角色数且至少为1）。",
}

youmi:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(youmi.name) and
      data.card.trueName == "slash"
  end,
  on_use = function(self, event, target, player, data)
    local n = #table.filter(player.room:getAlivePlayers(false), function (p)
      return table.find(p:getEquipCards(Card.SubtypeTreasure), function (c)
        return c.name == "qiansiweiyang"
      end) ~= nil
    end)
    data.additionalDamage = (data.additionalDamage or 0) + math.max(n, 1)
  end,
})

youmi:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope, card)
    if player:hasSkill(youmi.name) and card and card.trueName == "slash" then
      local n = #table.filter(Fk:currentRoom().alive_players, function (p)
        return table.find(p:getEquipCards(Card.SubtypeTreasure), function (c)
          return c.name == "qiansiweiyang"
        end) ~= nil
      end)
      return math.max(n, 1)
    end
  end,
})

return youmi
