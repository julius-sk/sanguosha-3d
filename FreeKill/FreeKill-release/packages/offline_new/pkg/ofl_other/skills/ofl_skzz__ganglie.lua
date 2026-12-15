
local ganglie = fk.CreateSkill {
  name = "ofl_skzz__ganglie",
}

Fk:loadTranslationTable{
  ["ofl_skzz__ganglie"] = "刚烈",
  [":ofl_skzz__ganglie"] = "当你受到1点伤害后，你可以弃置伤害来源一张牌，"..
  "若此牌为红色，对伤害来源造成1点伤害；若此牌为黑色，你摸一张牌。",

  ["#ofl_skzz__ganglie-invoke"] = "刚烈：你可以弃置 %dest 一张牌，若为红色对其造成1点伤害，若为黑色你摸一张牌",
  ["#ofl_skzz__ganglie-discard"] = "刚烈：弃置 %dest 一张牌，若为红色对其造成1点伤害，若为黑色你摸一张牌",

  ["$ofl_skzz__ganglie1"] = "骨肉之创，不共戴天！",
  ["$ofl_skzz__ganglie2"] = "伤之必报，何畏生死！",
}

ganglie:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function (self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(ganglie.name) and
      data.from and not data.from:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local yes = table.find(data.from:getCardIds("he"), function (id)
      return not player:prohibitDiscard(id)
    end)
    if yes then
      if room:askToSkillInvoke(player, {
        skill_name = ganglie.name,
        prompt = "#ofl_skzz__ganglie-invoke::"..data.from.id,
      }) then
        event:setCostData(self, { tos = { data.from } })
        return true
      end
    else
      room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = ganglie.name,
        pattern = "false",
        prompt = "#ofl_skzz__ganglie-invoke",
        cancelable = true,
      })
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card
    if data.from == player then
      card = room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = ganglie.name,
        prompt = "#ofl_skzz__ganglie-discard::"..data.from.id,
        cancelable = false,
        skip = true,
      })[1]
    else
      card = room:askToChooseCard(player, {
        target = data.from,
        flag = "he",
        skill_name = ganglie.name,
        prompt = "#ofl_skzz__ganglie-discard::"..data.from.id,
      })
    end
    local color = Fk:getCardById(card).color
    room:throwCard(card, ganglie.name, data.from, player)
    if color == Card.Red and not data.from.dead then
      room:damage{
        from = player,
        to = data.from,
        damage = 1,
        skillName = ganglie.name,
      }
    elseif color == Card.Black and not player.dead then
      player:drawCards(1, ganglie.name)
    end
  end,
})

return ganglie
