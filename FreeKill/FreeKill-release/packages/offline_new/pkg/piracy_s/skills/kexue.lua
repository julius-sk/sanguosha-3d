
local kexue = fk.CreateSkill{
  name = "ofl__kexue",
}

Fk:loadTranslationTable{
  ["ofl__kexue"] = "渴血",
  [":ofl__kexue"] = "每回合限一次，你可以将任意张非伤害牌当一张需等量【闪】抵消的【杀】使用，若此【杀】造成伤害且目标未使用【闪】响应，"..
  "你可以吸取其1点体力上限。",

  ["#ofl__kexue"] = "渴血：将任意张非伤害牌当一张需等量【闪】抵消的【杀】使用",
  ["#ofl__kexue-invoke"] = "渴血：是否吸取 %dest 1点体力上限？",
}

kexue:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#ofl__kexue",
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
    card.skillName = kexue.name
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

kexue:addEffect(fk.TargetSpecified, {
  can_refresh = function (self, event, target, player, data)
    return target == player and table.contains(data.card.skillNames, kexue.name)
  end,
  on_refresh = function (self, event, target, player, data)
    data:setResponseTimes(#data.card.subcards)
  end,
})

kexue:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(kexue.name) and
      data.card and table.contains(data.card.skillNames, kexue.name) and
      not data.to.dead and data.by_user then
      local effect_event = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
      if effect_event and effect_event.data.card == data.card then
        return not table.find(effect_event.data.cardsResponded or {}, function(card)
          return card.trueName == "jink"
        end)
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = kexue.name,
      prompt = "#ofl__kexue-invoke::"..data.to.id,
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

return kexue
