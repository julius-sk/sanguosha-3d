
local chezheng = fk.CreateSkill {
  name = "ofl_ex__chezheng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_ex__chezheng"] = "掣政",
  [":ofl_ex__chezheng"] = "锁定技，你对攻击范围内不包含你的角色使用牌时，弃置一张牌；一名角色受到非实体牌造成的伤害后，你弃置其一张牌。",

  ["#ofl_ex__chezheng-discard"] = "掣政：弃置 %dest 一张牌",
}

chezheng:addEffect(fk.CardUsing, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chezheng.name) and
      not player:isNude() and
      table.find(data.tos, function (p)
        return not player:inMyAttackRange(p)
      end)
  end,
  on_use = function(self, event, target, player, data)
    player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = chezheng.name,
      cancelable = false,
    })
  end,
})

chezheng:addEffect(fk.Damaged, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(chezheng.name) and
      (data.card == nil or #Card:getIdList(data.card) == 0) and
      not target:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if target == player then
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = chezheng.name,
        prompt = "#ofl_ex__chezheng-discard::"..player.id,
        cancelable = false,
      })
    else
      local id = room:askToChooseCard(player, {
        target = target,
        flag = "he",
        skill_name = chezheng.name,
        prompt = "#ofl_ex__chezheng-discard::"..target.id,
      })
      room:throwCard(id, chezheng.name, target, player)
    end
  end,
})

return chezheng
