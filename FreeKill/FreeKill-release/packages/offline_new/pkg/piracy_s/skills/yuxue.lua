
local yuxue = fk.CreateSkill{
  name = "ofl__yuxue",
}

Fk:loadTranslationTable{
  ["ofl__yuxue"] = "浴血",
  [":ofl__yuxue"] = "每回合限一次，你可以将任意张非伤害牌当一张可指定等量目标且无距离限制的【杀】使用，你可以吸取因此受伤目标角色的1点体力上限。",

  ["#ofl__yuxue"] = "浴血：将任意张非伤害牌当一张可以指定等量目标的【杀】使用",
  ["#ofl__yuxue-invoke"] = "浴血：是否吸取 %dest 1点体力上限？",
}

yuxue:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#ofl__yuxue",
  filter_pattern = {
    min_num = 1,
    max_num = 999,
    pattern = "",
  },
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return not Fk:getCardById(to_select).is_damage_card
  end,
  view_as = function(self, player, cards)
    if #cards == 0 then return end
    local card = Fk:cloneCard("slash")
    card.skillName = yuxue.name
    card:addSubcards(cards)
    return card
  end,
  enabled_at_play = function (self, player)
    return player:usedSkillTimes(self.name, Player.HistoryTurn) == 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and player:usedSkillTimes(self.name, Player.HistoryTurn) == 0
  end,
})

yuxue:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return card and table.contains(card.skillNames, yuxue.name)
  end,
  extra_target_func = function(self, player, skill, card)
    if card and table.contains(card.skillNames, yuxue.name) then
      return #Card:getIdList(card) - 1
    end
  end,
})

yuxue:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yuxue.name) and
      data.card and table.contains(data.card.skillNames, yuxue.name) and
      not data.to.dead and data.by_user
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = yuxue.name,
      prompt = "#ofl__yuxue-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(data.to, -1)
    if not player.dead then
      room:changeMaxHp(player, 1)
    end
  end,
})

return yuxue
