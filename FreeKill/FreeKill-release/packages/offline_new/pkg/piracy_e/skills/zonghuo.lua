local zonghuo = fk.CreateSkill {
  name = "ofl__zonghuo",
}

Fk:loadTranslationTable{
  ["ofl__zonghuo"] = "纵火",
  [":ofl__zonghuo"] = "你可以将红色牌当【火攻】使用。当你使用【火攻】结算结束后，若未造成伤害，你可以弃置目标角色一张牌。",

  ["#ofl__zonghuo"] = "纵火：你可以将一张红色牌当【火攻】使用",
  ["#ofl__zonghuo-invoke"] = "纵火：你可以弃置目标角色一张牌",
}

zonghuo:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "fire_attack",
  prompt = "#ofl__zonghuo",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|red",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("fire_attack")
    card.skillName = zonghuo.name
    card:addSubcard(cards[1])
    return card
  end,
})

zonghuo:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(zonghuo.name) and
      data.card.trueName == "fire_attack" and not data.damageDealt and
      table.find(data.tos, function (p)
        return not p:isNude()
      end)
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = zonghuo.name,
      prompt = "#ofl__zonghuo-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getAlivePlayers()) do
      if player.dead then return end
      if table.contains(data.tos, p) and not p:isNude() then
        if p == player then
          room:askToDiscard(player, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = zonghuo.name,
            cancelable = false,
          })
        else
          room:doIndicate(player, {p})
          local card = room:askToChooseCard(player, {
            target = p,
            flag = "he",
            skill_name = zonghuo.name,
          })
          room:throwCard(card, zonghuo.name, p, player)
        end
      end
    end
  end,
})

return zonghuo
