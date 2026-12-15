
local taiping = fk.CreateSkill {
  name = "taiping",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["taiping"] = "太平",
  [":taiping"] = "锁定技，当你受到敌方角色造成的1点伤害后，伤害来源须弃置两张花色不同的手牌，否则失去1点体力。",

  ["#taiping-discard"] = "太平：弃置两张花色不同的手牌，否则失去1点体力",
}

taiping:addAuxActiveSkill("#taiping_active", {
  card_num = 2,
  target_num = 0,
  card_filter = function (self, player, to_select, selected)
    return not player:prohibitDiscard(to_select) and
      table.contains(player:getCardIds("h"), to_select) and
      not table.find(selected, function (id)
        return Fk:getCardById(id):compareSuitWith(Fk:getCardById(to_select))
      end)
  end,
})

taiping:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(taiping.name) and
      data.from and player:isEnemy(data.from) and not data.from.dead
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.from } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(data.from, {
      skill_name = "#taiping_active",
      prompt = "#taiping-discard",
      cancelable = true,
    })
    if success and dat then
      room:throwCard(dat.cards, taiping.name, data.from, data.from)
    else
      room:loseHp(data.from, 1, taiping.name)
    end
  end,
})

return taiping
