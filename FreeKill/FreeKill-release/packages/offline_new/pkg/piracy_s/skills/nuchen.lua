local nuchen = fk.CreateSkill {
  name = "ofl__nuchen",
  tags = { Skill.AttachedKingdom },
  attached_kingdom = { "wei" },
}

Fk:loadTranslationTable{
  ["ofl__nuchen"] = "怒嗔",
  [":ofl__nuchen"] = "魏势力技，出牌阶段限一次，你可以展示一名其他角色的一张手牌，然后你选择一项：1.弃置一张相同花色的牌，对其造成1点伤害；"..
  "2.获得此牌。",

  ["#ofl__nuchen"] = "怒嗔：展示一名角色一张手牌，然后选择弃置同花色牌对其造成伤害或获得此牌",
  ["#ofl__nuchen-discard"] = "怒嗔：弃置一张%arg牌对 %dest 造成1点伤害，或点“取消”获得%arg",

  ["$ofl__nuchen1"] = "触关某之逆鳞者，杀无赦！",
  ["$ofl__nuchen2"] = "天下碌碌之辈，安敢小觑关某？！",
}

nuchen:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl__nuchen",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(nuchen.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local card = room:askToChooseCard(player, {
      target = target,
      flag = "h",
      skill_name = nuchen.name,
    })
    target:showCards(card)
    local suit = Fk:getCardById(card):getSuitString()
    if player.dead then return end
    local cards = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = nuchen.name,
      cancelable = true,
      pattern = ".|.|"..suit,
      prompt = "#ofl__nuchen-discard::"..target.id..":"..Fk:getCardById(card):toLogString(),
    })
    if target.dead then return end
    if #cards > 0 then
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = nuchen.name,
      }
    elseif not player.dead and table.contains(target:getCardIds("h"), card) then
      room:moveCardTo(card, Player.Hand, player, fk.ReasonPrey, nuchen.name, nil, false, player)
    end
  end,
})

return nuchen
