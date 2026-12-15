
local fengpo = fk.CreateSkill{
  name = "ofl2__fengpo",
}

Fk:loadTranslationTable{
  ["ofl2__fengpo"] = "凤魄",
  [":ofl2__fengpo"] = "出牌阶段内限一次，当你使用【杀】或伤害类锦囊牌指定唯一目标后，你可以弃置任意张<font color='red'>♦</font>手牌，"..
  "然后选择一项：1.摸2X张牌；2.此牌造成的伤害+X（X为你弃置的牌数）。",

  ["#ofl2__fengpo-invoke"] = "凤魄：弃置任意张<font color='red'>♦</font>手牌，摸两倍的牌或令此牌伤害增加弃牌数",
  ["ofl2__fengpo_damage"] = "伤害增加",

  ["$ofl2__fengpo1"] = "",
  ["$ofl2__fengpo2"] = "",
}

fengpo:addAuxActiveSkill("#ofl2__fengpo_active", {
  min_card_num = 1,
  target_num = 0,
  interaction = UI.OptionBox { options = { "draw_card", "ofl2__fengpo_damage" }, direct_send = true },
  card_filter = function (self, player, to_select, selected)
    return table.contains(player:getCardIds("h"), to_select) and
      Fk:getCardById(to_select).suit == Card.Diamond and not player:prohibitDiscard(to_select)
  end,
})

fengpo:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fengpo.name) and
      data.card.is_damage_card and data:isOnlyTarget(data.to) and
      not player:isKongcheng() and player.phase == Player.Play and
      player:usedSkillTimes(fengpo.name, Player.HistoryPhase) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ofl2__fengpo_active",
      prompt = "#ofl2__fengpo-invoke",
    })
    if success and dat then
      event:setCostData(self, { cards = dat.cards, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    local choice = event:getCostData(self).choice
    room:throwCard(cards, fengpo.name, player, player)
    if choice == "draw_card" then
      if not player.dead then
        player:drawCards(2 * #cards, fengpo.name)
      end
    else
      data.additionalDamage = (data.additionalDamage or 0) + #cards
    end
  end,
})

return fengpo
