local koujing = fk.CreateSkill {
  name = "sxfy__koujing",
}

Fk:loadTranslationTable{
  ["sxfy__koujing"] = "寇旌",
  [":sxfy__koujing"] = "出牌阶段限一次，你可以将任意张手牌当一张无距离次数限制的【杀】使用；"..
  "其他角色受到此【杀】造成的伤害后，其可以与你交换手牌。",

  ["#sxfy__koujing"] = "寇旌：将任意张手牌当一张无距离次数限制的【杀】使用",
  ["#sxfy__koujing-ask"] = "寇旌：是否与 %src 交换手牌？",
}

koujing:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#sxfy__koujing",
  card_filter = function(self, player, to_select, selected)
    return table.contains(player:getHandlyIds(), to_select)
  end,
  view_as = function(self, player, cards)
    if #cards == 0 then return end
    local card = Fk:cloneCard("slash")
    card.skillName = koujing.name
    card:addSubcards(cards)
    return card
  end,
  before_use = function(self, player, use)
    use.extraUse = true
  end,
  enabled_at_play = function (self, player)
    return player:usedSkillTimes(koujing.name, Player.HistoryPhase) == 0
  end,
})

koujing:addEffect(fk.Damaged, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return data.from and data.from == player and target ~= player and not player.dead and
      data.card and table.contains(data.card.skillNames, koujing.name) and
      not(player:isKongcheng() and target:isKongcheng())
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(target, {
      skill_name = koujing.name,
      prompt = "#sxfy__koujing-ask:"..player.id,
    }) then
      room:swapCards(target, {
        { target, target:getCardIds("h") },
        { player, player:getCardIds("h") },
      }, koujing.name)
    end
  end,
})

koujing:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return card and table.contains(card.skillNames, koujing.name)
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, koujing.name)
  end,
})

return koujing
