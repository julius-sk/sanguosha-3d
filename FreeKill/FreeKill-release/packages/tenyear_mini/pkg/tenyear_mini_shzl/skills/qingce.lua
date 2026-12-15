
local qingce = fk.CreateSkill {
  name = "ty_m__qingce",
}

Fk:loadTranslationTable{
  ["ty_m__qingce"] = "清侧",
  [":ty_m__qingce"] = "出牌阶段，你可以获得一张“荣”，然后弃置一名角色区域内的一张牌。",

  ["#ty_m__qingce"] = "清侧：你可以获得一张“荣”，弃置一名角色区域内的一张牌",
  ["#ty_m__qingce-discard"] = "清侧：弃置 %dest 区域内的一张牌",

  ["$ty_m__qingce1"] = "感明帝之恩，清君侧之贼。",
  ["$ty_m__qingce2"] = "得太后手诏，清奸佞乱臣。",
}

qingce:addEffect("active", {
  anim_type = "control",
  target_num = 1,
  card_num = 1,
  prompt = "#qingce",
  expand_pile = "$guanqiujian__glory",
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getPile("$guanqiujian__glory"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return not to_select:isAllNude()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:moveCardTo(effect.cards, Card.PlayerHand, player, fk.ReasonJustMove, qingce.name, nil, false, player)
    if player.dead or target.dead then return end
    if #target:getCardIds("hej") > 0 then
      if target == player then
        local cards = table.filter(player:getCardIds("hej"), function (id)
          return not player:prohibitDiscard(id)
        end)
        if #cards == 0 then return end
        cards = room:askToCards(player, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = qingce.name,
          pattern = tostring(Exppattern{ id = cards }),
          cancelable = false,
          prompt = "#ty_m__qingce-discard::" .. target.id,
          expand_pile = player:getCardIds("j"),
        })
        room:throwCard(cards, qingce.name, target, player)
      else
        local card = room:askToChooseCard(player, {
          target = target,
          flag = "hej",
          skill_name = qingce.name,
          prompt = "#ty_m__qingce-discard::" .. target.id,
        })
        room:throwCard(card, qingce.name, target, player)
      end
    end
  end,
})

return qingce
